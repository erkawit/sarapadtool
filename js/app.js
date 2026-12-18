/**
 * SarapadTool - Core Application Module
 * Auth: MySQL database via PHP API (bcrypt + Google OAuth)
 * Quota: Usage count (10 items per IP for guests, unlimited for members)
 * Data: localStorage for logs, short URLs, and UI state
 */

const App = (() => {
    // --- Configuration ---
    const CONFIG = {
        APP_NAME: 'SarapadTool',
        API_BASE: '/api/', // Vercel Node.js Serverless APIs backed by Neon Postgres
        PREFIX: '', // path prefix for subdirectories
        GUEST_USAGE_LIMIT: 10, // max actions per tool for guests (by IP)
        GOOGLE_CLIENT_ID: '831aborb6-dummy.apps.googleusercontent.com', // Replace with real Google Client ID
    };

    function setBaseUrl(url) {
        CONFIG.API_BASE = url;
    }

    // --- LocalStorage DB Helpers ---
    function dbGet(key, fallback) {
        try {
            const v = localStorage.getItem('spt_' + key);
            return v ? JSON.parse(v) : (fallback !== undefined ? fallback : null);
        } catch { return fallback !== undefined ? fallback : null; }
    }
    function dbSet(key, value) {
        localStorage.setItem('spt_' + key, JSON.stringify(value));
    }

    // --- Auth Module (Database-backed via PHP API) ---
    const Auth = {
        getCurrentUser() {
            return dbGet('current_user', null);
        },

        isLoggedIn() {
            return !!this.getCurrentUser();
        },

        async refreshProfile() {
            try {
                const res = await fetch(CONFIG.API_BASE + 'auth?action=get_profile', {
                    method: 'GET',
                    credentials: 'include'
                });
                const json = await res.json();
                if (json.success && json.user) {
                    const userSession = {
                        id: json.user.id,
                        full_name: json.user.full_name,
                        email: json.user.email,
                        username: json.user.username || null,
                        avatar: json.user.avatar || null,
                        role: json.user.role,
                        provider: json.user.provider || 'email',
                        storage_used: json.user.storage_used || 0,
                        max_storage: json.user.max_storage || 31457280,
                        can_use_ytdl: !!json.user.can_use_ytdl,
                        created_at: json.user.created_at,
                    };
                    dbSet('current_user', userSession);
                    return userSession;
                }
            } catch (e) { console.error(e); }
            return null;
        },

        async register(name, email, password, username = '') {
            try {
                const res = await fetch(CONFIG.API_BASE + 'auth', {
                    method: 'POST',
                    credentials: 'include',
                    headers: { 'Content-Type': 'application/json' },
                    body: JSON.stringify({ action: 'register', name, email, password, username })
                });
                const data = await res.json();
                if (data.success && data.user) {
                    dbSet('current_user', data.user);
                    dbSet('current_user_id', data.user.id);
                }
                return data;
            } catch (err) {
                return { success: false, message: 'ไม่สามารถเชื่อมต่อเซิร์ฟเวอร์ได้: ' + err.message };
            }
        },

        async login(identifier, password) {
            try {
                const res = await fetch(CONFIG.API_BASE + 'auth', {
                    method: 'POST',
                    credentials: 'include',
                    headers: { 'Content-Type': 'application/json' },
                    body: JSON.stringify({ action: 'login', email: identifier, password })
                });
                const data = await res.json();
                if (data.success && data.user) {
                    const userSession = {
                        id: data.user.id,
                        full_name: data.user.full_name,
                        email: data.user.email,
                        username: data.user.username || null,
                        avatar: data.user.avatar || null,
                        role: data.user.role,
                        provider: data.user.provider || 'email',
                        storage_used: data.user.storage_used || 0,
                        max_storage: data.user.max_storage || 31457280,
                        can_use_ytdl: !!data.user.can_use_ytdl,
                        created_at: data.user.created_at,
                    };
                    dbSet('current_user', userSession);
                    dbSet('current_user_id', userSession.id);
                }
                return data;
            } catch (err) {
                return { success: false, message: 'ไม่สามารถเชื่อมต่อเซิร์ฟเวอร์ได้: ' + err.message };
            }
        },

        async googleLogin(googleUser) {
            try {
                const res = await fetch(CONFIG.API_BASE + 'auth', {
                    method: 'POST',
                    credentials: 'include',
                    headers: { 'Content-Type': 'application/json' },
                    body: JSON.stringify({
                        action: 'google_login',
                        email: googleUser.email,
                        name: googleUser.name,
                        google_id: googleUser.sub || googleUser.id,
                        avatar: googleUser.picture || '',
                    })
                });
                const data = await res.json();
                if (data.success && data.user) {
                    const userSession = {
                        id: data.user.id,
                        full_name: data.user.full_name,
                        email: data.user.email,
                        avatar: data.user.avatar || googleUser.picture || null,
                        role: data.user.role,
                        provider: data.user.provider || 'google',
                        storage_used: data.user.storage_used || 0,
                        max_storage: data.user.max_storage || 31457280,
                        can_use_ytdl: !!data.user.can_use_ytdl,
                        created_at: data.user.created_at,
                    };
                    dbSet('current_user', userSession);
                    dbSet('current_user_id', userSession.id);
                }
                return data;
            } catch (err) {
                return { success: false, message: 'ไม่สามารถเชื่อมต่อเซิร์ฟเวอร์ได้: ' + err.message };
            }
        },

        logout() {
            localStorage.removeItem('spt_current_user');
            localStorage.removeItem('spt_current_user_id');
            fetch(CONFIG.API_BASE + 'auth?action=logout', { method: 'POST', credentials: 'include' }).catch(() => {});
        },

        confirmLogout() {
            Swal.fire({
                title: 'ยืนยันออกจากระบบ',
                text: "คุณต้องการออกจากระบบใช่หรือไม่?",
                icon: 'warning',
                showCancelButton: true,
                confirmButtonColor: '#ef4444',
                cancelButtonColor: '#3b82f6',
                confirmButtonText: 'ออกจากระบบ',
                cancelButtonText: 'ยกเลิก',
                reverseButtons: true
            }).then((result) => {
                if (result.isConfirmed) {
                    this.logout();
                    location.href = 'index.html';
                }
            });
        },

        // Edit own profile (name, username, email)
        showEditProfile() {
            const u = this.getCurrentUser();
            if (!u) return;
            Swal.fire({
                title: '<i class="fas fa-user-edit mr-2 text-blue-500"></i>แก้ไขข้อมูลส่วนตัว',
                html: `
                    <div class="text-left space-y-3 pt-1">
                        <div>
                            <label class="block text-xs font-semibold text-gray-500 uppercase tracking-wider mb-1">ชื่อ-นามสกุล</label>
                            <input id="ep-name" type="text" value="${u.full_name || ''}" class="w-full border border-gray-200 rounded-lg px-3 py-2 text-sm focus:border-blue-500 focus:outline-none" placeholder="ชื่อ-นามสกุล">
                        </div>
                        <div>
                            <label class="block text-xs font-semibold text-gray-500 uppercase tracking-wider mb-1">Username</label>
                            <input id="ep-username" type="text" value="${u.username || ''}" class="w-full border border-gray-200 rounded-lg px-3 py-2 text-sm focus:border-blue-500 focus:outline-none" placeholder="a-z, 0-9, _ (3-30 ตัว)" pattern="[a-z0-9_]{3,30}">
                        </div>
                        <div>
                            <label class="block text-xs font-semibold text-gray-500 uppercase tracking-wider mb-1">อีเมล</label>
                            <input id="ep-email" type="email" value="${u.email || ''}" class="w-full border border-gray-200 rounded-lg px-3 py-2 text-sm focus:border-blue-500 focus:outline-none" placeholder="your@email.com">
                        </div>
                    </div>`,
                showCancelButton: true,
                confirmButtonText: 'บันทึก',
                cancelButtonText: 'ยกเลิก',
                confirmButtonColor: '#3b82f6',
                preConfirm: () => ({
                    full_name: document.getElementById('ep-name').value.trim(),
                    username: document.getElementById('ep-username').value.trim(),
                    email: document.getElementById('ep-email').value.trim(),
                })
            }).then(async (res) => {
                if (!res.isConfirmed) return;
                const { full_name, username, email } = res.value;
                if (!full_name || !email) { Swal.fire('ข้อผิดพลาด', 'กรุณากรอกชื่อและอีเมล', 'warning'); return; }
                try {
                    const r = await fetch(CONFIG.API_BASE + 'auth', {
                        method: 'POST',
                        credentials: 'include',
                        headers: { 'Content-Type': 'application/json' },
                        body: JSON.stringify({ action: 'update_profile', user_id: u.id, full_name, username, email })
                    });
                    const data = await r.json();
                    if (data.success) {
                        // Update localStorage session
                        const updated = { ...u, full_name, username: username || null, email };
                        dbSet('current_user', updated);
                        await Swal.fire({ icon: 'success', title: 'อัปเดตสำเร็จ!', timer: 1500, showConfirmButton: false });
                        location.reload();
                    } else {
                        Swal.fire('ไม่สำเร็จ', data.message, 'error');
                    }
                } catch (e) { Swal.fire('เซิร์ฟเวอร์ผิดพลาด', e.message, 'error'); }
            });
        },

        // Change own password
        showChangePassword() {
            const u = this.getCurrentUser();
            if (!u) return;
            Swal.fire({
                title: '<i class="fas fa-key mr-2 text-amber-500"></i>เปลี่ยนรหัสผ่าน',
                html: `
                    <div class="text-left space-y-3 pt-1">
                        <div>
                            <label class="block text-xs font-semibold text-gray-500 uppercase tracking-wider mb-1">รหัสผ่านเดิม</label>
                            <input id="cp-old" type="password" class="w-full border border-gray-200 rounded-lg px-3 py-2 text-sm focus:border-amber-500 focus:outline-none" placeholder="••••••••">
                        </div>
                        <div>
                            <label class="block text-xs font-semibold text-gray-500 uppercase tracking-wider mb-1">รหัสผ่านใหม่</label>
                            <input id="cp-new" type="password" class="w-full border border-gray-200 rounded-lg px-3 py-2 text-sm focus:border-amber-500 focus:outline-none" placeholder="•••••••• (อย่างน้อย 6 ตัว)">
                        </div>
                        <div>
                            <label class="block text-xs font-semibold text-gray-500 uppercase tracking-wider mb-1">ยืนยันรหัสผ่านใหม่</label>
                            <input id="cp-confirm" type="password" class="w-full border border-gray-200 rounded-lg px-3 py-2 text-sm focus:border-amber-500 focus:outline-none" placeholder="••••••••">
                        </div>
                    </div>`,
                showCancelButton: true,
                confirmButtonText: 'เปลี่ยนรหัสผ่าน',
                cancelButtonText: 'ยกเลิก',
                confirmButtonColor: '#f59e0b',
                preConfirm: () => {
                    const oldP = document.getElementById('cp-old').value;
                    const newP = document.getElementById('cp-new').value;
                    const conP = document.getElementById('cp-confirm').value;
                    if (!oldP || !newP || !conP) { Swal.showValidationMessage('กรุณากรอกข้อมูลให้ครบ'); return false; }
                    if (newP.length < 6) { Swal.showValidationMessage('รหัสผ่านใหม่ต้องมีอย่างน้อย 6 ตัวอักษร'); return false; }
                    if (newP !== conP) { Swal.showValidationMessage('รหัสผ่านใหม่ไม่ตรงกัน'); return false; }
                    return { old_password: oldP, new_password: newP };
                }
            }).then(async (res) => {
                if (!res.isConfirmed) return;
                try {
                    const r = await fetch(CONFIG.API_BASE + 'auth', {
                        method: 'POST',
                        credentials: 'include',
                        headers: { 'Content-Type': 'application/json' },
                        body: JSON.stringify({ action: 'change_password', user_id: u.id, ...res.value })
                    });
                    const data = await r.json();
                    if (data.success) {
                        await Swal.fire({ icon: 'success', title: 'เปลี่ยนรหัสผ่านสำเร็จ!', text: 'กรุณาล็อกอินใหม่', timer: 2000, showConfirmButton: false });
                        this.logout();
                        location.href = 'login.html';
                    } else {
                        Swal.fire('ไม่สำเร็จ', data.message, 'error');
                    }
                } catch (e) { Swal.fire('เซิร์ฟเวอร์ผิดพลาด', e.message, 'error'); }
            });
        },
    };

    // --- Usage Tracking Module ---
    const Usage = {
        // Check usage count for a tool (for guest users, tracked by IP on server)
        async checkUsage(toolName) {
            if (Auth.isLoggedIn()) {
                // Logged-in users have unlimited access
                return { allowed: true, count: 0, limit: Infinity };
            }
            try {
                const res = await fetch(CONFIG.API_BASE + 'auth', {
                    method: 'POST',
                    headers: { 'Content-Type': 'application/json' },
                    body: JSON.stringify({ action: 'check_usage', tool: toolName })
                });
                const data = await res.json();
                if (data.success) {
                    return {
                        allowed: data.count < CONFIG.GUEST_USAGE_LIMIT,
                        count: data.count,
                        limit: CONFIG.GUEST_USAGE_LIMIT,
                    };
                }
            } catch (e) { }
            // Fallback: allow if server unreachable
            return { allowed: true, count: 0, limit: CONFIG.GUEST_USAGE_LIMIT };
        },

        // Track usage for a tool
        async trackUsage(toolName) {
            const userId = Auth.isLoggedIn() ? Auth.getCurrentUser().id : null;
            try {
                await fetch(CONFIG.API_BASE + 'auth', {
                    method: 'POST',
                    headers: { 'Content-Type': 'application/json' },
                    body: JSON.stringify({
                        action: 'track_usage',
                        tool: toolName,
                        user_id: userId,
                    })
                });
            } catch (e) { }
        },

        // Helper: check and show warning if limit reached
        async canUse(toolName) {
            const usage = await this.checkUsage(toolName);
            if (!usage.allowed) {
                if (typeof Swal !== 'undefined') {
                    Swal.fire({
                        icon: 'warning',
                        title: 'ถึงขีดจำกัดการใช้งาน',
                        html: `<p>ท่านใช้เครื่องมือนี้ครบ <b>${usage.limit} รายการ</b>แล้ว</p>
                               <p class="mt-2 text-sm text-gray-500">สมัครสมาชิกหรือเข้าสู่ระบบเพื่อใช้งานไม่จำกัด</p>`,
                        confirmButtonText: 'เข้าสู่ระบบ / สมัครสมาชิก',
                        showCancelButton: true,
                        cancelButtonText: 'ปิด',
                    }).then(r => {
                        if (r.isConfirmed) location.href = 'login.html';
                    });
                }
                return false;
            }
            return true;
        },

        // Track + Log combined helper
        async use(toolName) {
            const canUse = await this.canUse(toolName);
            if (canUse) {
                await this.trackUsage(toolName);
                // Refresh stats immediately
                if (window.App && App.Stats) App.Stats.fetch(toolName);
            }
            return canUse;
        }
    };

    // --- Logging Module ---
    const Logs = {
        getAll() { return dbGet('activity_logs', []); },
        add(action, inputSize = 0, outputSize = 0, status = 'success', details = '') {
            const logs = this.getAll();
            logs.unshift({
                id: 'log_' + Date.now(),
                user_id: dbGet('current_user_id', 'guest'),
                action,
                input_size: inputSize,
                output_size: outputSize,
                status,
                details,
                created_at: new Date().toLocaleString('th-TH')
            });
            // Keep latest 200
            if (logs.length > 200) logs.length = 200;
            dbSet('activity_logs', logs);
        },
        getForCurrentUser(limit = 10) {
            const userId = dbGet('current_user_id', 'guest');
            return this.getAll().filter(l => l.user_id === userId).slice(0, limit);
        }
    };

    // --- URL Shortener Module ---
    const ShortURL = {
        getAll() { return dbGet('short_urls', []); },
        create(originalUrl) {
            const urls = this.getAll();
            const code = Math.random().toString(36).substr(2, 6);
            const entry = {
                id: 'su_' + Date.now(),
                user_id: dbGet('current_user_id', 'guest'),
                original_url: originalUrl,
                short_code: code,
                clicks: 0,
                created_at: new Date().toLocaleString('th-TH')
            };
            urls.unshift(entry);
            dbSet('short_urls', urls);
            return entry;
        },
        findByCode(code) {
            return this.getAll().find(u => u.short_code === code);
        },
        incrementClick(code) {
            const urls = this.getAll();
            const idx = urls.findIndex(u => u.short_code === code);
            if (idx !== -1) { urls[idx].clicks++; dbSet('short_urls', urls); }
        },
        getForCurrentUser() {
            const userId = dbGet('current_user_id', 'guest');
            return this.getAll().filter(u => u.user_id === userId);
        }
    };

    // --- UI Helpers ---
    function formatBytes(bytes) {
        if (bytes === 0) return '0 B';
        const k = 1024;
        const sizes = ['B', 'KB', 'MB', 'GB'];
        const i = Math.floor(Math.log(bytes) / Math.log(k));
        return parseFloat((bytes / Math.pow(k, i)).toFixed(2)) + ' ' + sizes[i];
    }

    // Check if current page is the homepage
    function isHomePage() {
        let path = location.pathname;
        if (path.endsWith('/')) path = path.slice(0, -1); // Remove trailing slash
        path = path.replace(/\.(html|php)$/, ''); // Remove extensions

        return path.endsWith('/index') || path.endsWith('/sarapadtool') || path === '';
    }

    function renderNavbar(containerId, prefix = '') {
        CONFIG.PREFIX = prefix; // Store prefix globally
        const user = Auth.getCurrentUser();
        const el = document.getElementById(containerId);
        if (!el) return;

        // Helper for prefixing links
        const p = (path) => prefix + path;

        // Back button for non-homepage OR forced by prefix
        let backBtn = '';
        if (!isHomePage() || prefix !== '') {
            backBtn = `
                <a href="${p('index')}" class="flex items-center gap-1.5 text-gray-400 hover:text-blue-600 bg-gray-100 hover:bg-blue-50 py-2 px-3 rounded-xl transition text-sm font-medium" title="กลับหน้าแรก">
                    <i class="fas fa-arrow-left"></i>
                    <span class="hidden sm:inline">หน้าแรก</span>
                </a>`;
        }

        let rightSide = '';
        if (user) {
            const roleLabel = user.role === 'admin'
                ? '<span class="text-xs bg-red-100 text-red-600 px-1.5 py-0.5 rounded-full font-bold ml-1">ADMIN</span>'
                : '';
            const avatarSrc = user.avatar
                ? user.avatar
                : `https://ui-avatars.com/api/?name=${encodeURIComponent(user.full_name)}&background=${user.role === 'admin' ? 'dc2626' : '3b82f6'}&color=fff&size=32&rounded=true&bold=true`;
            const providerIcon = user.provider && user.provider.includes('google')
                ? '<i class="fab fa-google text-[10px] text-red-400 ml-1"></i>'
                : '';

            // Admin Menu Button (Visible in Navbar)
            const adminBtn = user.role === 'admin'
                ? `<div class="hidden md:flex items-center gap-2 mr-3">
                     <a href="${p('admin_users')}" class="flex items-center gap-1.5 text-sm font-semibold text-gray-700 bg-white border border-gray-200 hover:bg-gray-50 hover:text-blue-600 py-1.5 px-3 rounded-lg transition shadow-sm group">
                        <div class="w-6 h-6 rounded-md bg-blue-100 text-blue-600 flex items-center justify-center group-hover:bg-blue-600 group-hover:text-white transition"><i class="fas fa-users-cog text-xs"></i></div>
                        <span>จัดการสมาชิก</span>
                     </a>
                     <a href="${p('admin_tipme')}" class="flex items-center gap-1.5 text-sm font-semibold text-gray-700 bg-white border border-gray-200 hover:bg-gray-50 hover:text-orange-600 py-1.5 px-3 rounded-lg transition shadow-sm group">
                        <div class="w-6 h-6 rounded-md bg-orange-100 text-orange-600 flex items-center justify-center group-hover:bg-orange-600 group-hover:text-white transition"><i class="fas fa-donate text-xs"></i></div>
                        <span>เช็คโดเนท</span>
                     </a>
                     <a href="${p('admin_reports')}" class="flex items-center gap-1.5 text-sm font-semibold text-gray-700 bg-white border border-gray-200 hover:bg-gray-50 hover:text-red-600 py-1.5 px-3 rounded-lg transition shadow-sm group">
                        <div class="w-6 h-6 rounded-md bg-red-100 text-red-600 flex items-center justify-center group-hover:bg-red-600 group-hover:text-white transition"><i class="fas fa-bug text-xs"></i></div>
                        <span>หน้าแจ้งปัญหา</span>
                     </a>
                   </div>`
                : '';

            rightSide = `
                <div class="flex items-center gap-3">
                    ${backBtn}
                    ${adminBtn}
                    <div class="hidden lg:flex items-center text-xs font-medium text-gray-500 bg-gray-100 py-1.5 px-3 rounded-full border border-gray-200">
                        <i class="fas fa-infinity mr-1.5 text-green-500"></i>
                        <span>ไม่จำกัด</span>
                    </div>
                    <div class="relative" id="userMenu">
                        <button onclick="document.getElementById('userDropdown').classList.toggle('hidden')" class="flex items-center gap-2 text-gray-700 hover:text-blue-600 font-medium bg-gray-50 hover:bg-blue-50 py-1.5 px-2 pr-3 rounded-xl transition border border-transparent hover:border-gray-200">
                            <img src="${avatarSrc}" class="w-8 h-8 rounded-full border border-gray-200" alt="" referrerpolicy="no-referrer">
                            <div class="hidden sm:flex flex-col items-start leading-none gap-0.5">
                                <span class="text-xs font-bold text-gray-800">${user.full_name}</span>
                                <span class="text-[10px] text-gray-400 font-medium uppercase tracking-wider">${user.role}</span>
                            </div>
                            <i class="fas fa-chevron-down text-xs text-gray-400 ml-1"></i>
                        </button>
                        <div id="userDropdown" class="absolute right-0 mt-2 w-60 bg-white rounded-xl shadow-xl py-2 hidden z-50 border border-gray-100 animate-fade-in origin-top-right">
                            <div class="px-4 py-3 border-b border-gray-50 bg-gray-50/50">
                                <p class="text-xs text-gray-400 uppercase tracking-wider font-bold mb-0.5">Signed in as</p>
                                <p class="font-semibold text-gray-800 text-sm truncate" title="${user.email}">${user.email}</p>
                                ${user.username ? `<p class="text-xs text-blue-500 font-medium">@${user.username}</p>` : ''}
                            </div>
                            ${user.role === 'admin' ? `
                                <a href="${p('admin_users')}" class="block md:hidden px-4 py-2.5 text-sm text-gray-700 hover:bg-gray-50 transition border-b border-gray-50"><i class="fas fa-users-cog mr-3 w-5 text-center text-blue-500"></i>จัดการสมาชิก</a>
                                <a href="${p('admin_tipme')}" class="block md:hidden px-4 py-2.5 text-sm text-gray-700 hover:bg-gray-50 transition border-b border-gray-50"><i class="fas fa-donate mr-3 w-5 text-center text-orange-500"></i>เช็คโดเนท</a>
                                <a href="${p('admin_reports')}" class="block md:hidden px-4 py-2.5 text-sm text-gray-700 hover:bg-gray-50 transition border-b border-gray-50"><i class="fas fa-bug mr-3 w-5 text-center text-red-500"></i>หน้าแจ้งปัญหา</a>
                            ` : ''}
                            <a href="${p('dashboard')}" class="block px-4 py-2.5 text-sm text-gray-700 hover:bg-gray-50 transition"><i class="fas fa-chart-bar mr-3 w-5 text-center text-blue-500"></i>Dashboard</a>
                            <a href="#" onclick="App.Auth.showEditProfile(); document.getElementById('userDropdown').classList.add('hidden'); return false;" class="block px-4 py-2.5 text-sm text-gray-700 hover:bg-blue-50 transition"><i class="fas fa-user-edit mr-3 w-5 text-center text-blue-500"></i>แก้ไขข้อมูลส่วนตัว</a>
                            <a href="#" onclick="App.Auth.showChangePassword(); document.getElementById('userDropdown').classList.add('hidden'); return false;" class="block px-4 py-2.5 text-sm text-gray-700 hover:bg-amber-50 transition"><i class="fas fa-key mr-3 w-5 text-center text-amber-500"></i>เปลี่ยนรหัสผ่าน</a>
                            <div class="border-t border-gray-50 my-1"></div>
                            <a href="#" onclick="App.Auth.confirmLogout(); return false;" class="block px-4 py-2.5 text-sm text-red-600 hover:bg-red-50 transition"><i class="fas fa-sign-out-alt mr-3 w-5 text-center"></i>ออกจากระบบ</a>
                        </div>
                    </div>
                </div>`;
        } else {
            rightSide = `
                <div class="flex items-center gap-3">
                    ${backBtn}
                    <a href="${p('login')}" class="flex items-center gap-2 text-sm bg-blue-600 text-white hover:bg-blue-700 py-2.5 px-5 rounded-xl font-semibold transition shadow-sm shadow-blue-500/20">
                        <i class="fas fa-sign-in-alt"></i> <span class="hidden sm:inline">เข้าสู่ระบบ</span>
                    </a>
                </div>`;
        }

        el.innerHTML = `
        <nav class="bg-white/80 backdrop-blur-lg shadow-sm border-b border-gray-100 sticky top-0 z-50">
            <div class="max-w-6xl mx-auto px-4 sm:px-6 lg:px-8">
                <div class="flex justify-between items-center h-16">
                    <a href="${p('index')}" class="flex items-center gap-2 text-2xl font-extrabold text-blue-600 hover:text-blue-700 transition group">
                        <img src="${p('img/logo.png')}" alt="SarapadTool" class="w-9 h-9 rounded-lg group-hover:scale-110 transition-transform" />
                        <span class="bg-gradient-to-r from-blue-600 to-indigo-600 bg-clip-text text-transparent">SarapadTool</span>
                    </a>
                    ${rightSide}
                </div>
            </div>
        </nav>`;

        // Close dropdown on outside click
        document.addEventListener('click', (e) => {
            const menu = document.getElementById('userMenu');
            const dropdown = document.getElementById('userDropdown');
            if (menu && dropdown && !menu.contains(e.target)) {
                dropdown.classList.add('hidden');
            }
        });
    }

    // --- File Tracker Module (24h auto-cleanup) ---
    const FileTracker = {
        /**
         * Track a file operation (upload → process → download)
         * After tracking, the file will be scheduled for auto-deletion in 24 hours
         * @param {Object} options - File tracking options
         * @param {string} options.tool - Tool name (e.g., 'pdf2img', 'resize', 'zip')
         * @param {string} options.originalFilename - Original uploaded filename
         * @param {number} options.fileSize - Original file size in bytes
         * @param {string} [options.outputFilename] - Generated output filename
         * @param {number} [options.outputSize] - Output file size in bytes
         * @param {string} [options.storedFilename] - Server-stored filename (if applicable)
         * @param {string} [options.filePath] - Server file path (if applicable)
         * @param {string} [options.outputPath] - Server output path (if applicable)
         * @returns {Promise<number|null>} file_id for later reference, or null on error
         */
        async trackFile(options) {
            const userId = Auth.isLoggedIn() ? Auth.getCurrentUser().id : null;
            try {
                const res = await fetch(CONFIG.API_BASE + 'cleanup', {
                    method: 'POST',
                    headers: { 'Content-Type': 'application/json' },
                    body: JSON.stringify({
                        action: 'track_file',
                        tool: options.tool,
                        original_filename: options.originalFilename,
                        file_size: options.fileSize || 0,
                        output_filename: options.outputFilename || '',
                        output_size: options.outputSize || 0,
                        stored_filename: options.storedFilename || '',
                        file_path: options.filePath || '',
                        output_path: options.outputPath || '',
                        user_id: userId,
                    })
                });
                const data = await res.json();
                if (data.success) {
                    return data.file_id;
                }
            } catch (e) {
                console.warn('FileTracker: failed to track file', e);
            }
            return null;
        },

        /**
         * Mark a file as downloaded and start the 24h countdown for auto-deletion
         * @param {Object} options - Download tracking options
         * @param {number} [options.fileId] - Specific file ID to mark
         * @param {string} [options.tool] - Tool name (marks latest undownloaded file for this tool)
         */
        async markDownloaded(options) {
            try {
                const res = await fetch(CONFIG.API_BASE + 'cleanup', {
                    method: 'POST',
                    headers: { 'Content-Type': 'application/json' },
                    body: JSON.stringify({
                        action: 'mark_downloaded',
                        file_id: options.fileId || 0,
                        tool: options.tool || '',
                    })
                });
                const data = await res.json();
                if (data.success) {
                    this._showCleanupNotice(options.tool || 'file');
                }
            } catch (e) {
                console.warn('FileTracker: failed to mark downloaded', e);
            }
        },

        /**
         * Combined: track file + mark as downloaded (for client-side processed tools)
         * Use this when the file is processed and downloaded immediately on the client
         * @param {Object} options - Same as trackFile options
         */
        async trackAndMarkDownloaded(options) {
            const fileId = await this.trackFile(options);
            if (fileId) {
                await this.markDownloaded({ fileId, tool: options.tool });
            }
            return fileId;
        },

        /**
         * Request manual cleanup (admin use or debugging)
         */
        async triggerCleanup() {
            try {
                const res = await fetch(CONFIG.API_BASE + 'cleanup', {
                    method: 'POST',
                    headers: { 'Content-Type': 'application/json' },
                    body: JSON.stringify({ action: 'cleanup' })
                });
                return await res.json();
            } catch (e) {
                console.warn('FileTracker: cleanup failed', e);
                return { success: false };
            }
        },

        /**
         * Get file activity history
         * @param {number} [limit=50] - Number of records to return
         */
        async getHistory(limit = 50) {
            const userId = Auth.isLoggedIn() ? Auth.getCurrentUser().id : null;
            try {
                const res = await fetch(CONFIG.API_BASE + 'cleanup', {
                    method: 'POST',
                    headers: { 'Content-Type': 'application/json' },
                    body: JSON.stringify({
                        action: 'get_file_history',
                        user_id: userId,
                        limit: limit,
                    })
                });
                return await res.json();
            } catch (e) {
                return { success: false, files: [] };
            }
        },

        /**
         * Show a subtle notification that files will be auto-cleaned
         * @private
         */
        _showCleanupNotice(toolName) {
            // Show SweetAlert toast notification
            if (typeof Swal !== 'undefined') {
                const Toast = Swal.mixin({
                    toast: true,
                    position: 'bottom-end',
                    showConfirmButton: false,
                    timer: 5000,
                    timerProgressBar: true,
                    didOpen: (toast) => {
                        toast.addEventListener('mouseenter', Swal.stopTimer);
                        toast.addEventListener('mouseleave', Swal.resumeTimer);
                    }
                });
                Toast.fire({
                    icon: 'info',
                    title: '🕐 ไฟล์จะถูกลบอัตโนมัติใน 24 ชม.',
                    text: 'ประวัติการใช้งานจะถูกเก็บไว้ในระบบ',
                });
            }
        }
    };

    // --- Stats Module (Real-time View/Usage) ---
    const Stats = {
        async fetch(toolName) {
            try {
                const res = await fetch(CONFIG.API_BASE + 'stats?action=view&tool=' + toolName);
                const data = await res.json();
                if (data.success) {
                    this.render(data);
                }
            } catch (e) {
                console.warn('Stats: failed to fetch', e);
            }
        },

        render(data) {
            // Find hero section title
            const h1 = document.querySelector('h1');
            if (!h1) return;

            // Check if stats container exists
            let statsEl = document.getElementById('toolStats');
            if (!statsEl) {
                statsEl = document.createElement('div');
                statsEl.id = 'toolStats';
                statsEl.className = 'flex items-center gap-4 mt-2 text-sm font-medium animate-fade-in opacity-90';
                h1.parentNode.appendChild(statsEl);
            }

            // Determine label based on tool
            let usageLabel = 'รายการ';
            if (data.tool === 'pdf2img' || data.tool === 'zip') usageLabel = 'ไฟล์';
            if (data.tool === 'resize') usageLabel = 'ภาพ';
            if (data.tool === 'shorten') usageLabel = 'ลิงก์';

            statsEl.innerHTML = `
                <div class="flex items-center gap-1.5 bg-white/20 backdrop-blur-md px-3 py-1 rounded-full text-white/90 shadow-sm border border-white/10" title="จำนวนผู้เข้าชม">
                    <i class="fas fa-eye text-xs"></i> <span>${data.views_formatted}</span>
                </div>
                <div class="flex items-center gap-1.5 bg-white/20 backdrop-blur-md px-3 py-1 rounded-full text-white/90 shadow-sm border border-white/10" title="จำนวนงานที่สำเร็จ">
                    <i class="fas fa-check-circle text-xs"></i> <span>${data.usage_formatted} ${usageLabel}</span>
                </div>
            `;
        }
    };

    function renderFooter(containerId, prefix = null) {
        // Use provided prefix or global one
        const pfx = prefix !== null ? prefix : CONFIG.PREFIX;
        const el = document.getElementById(containerId);
        if (!el) return;
        el.innerHTML = `
        <footer class="bg-gradient-to-br from-gray-900 to-blue-950 text-gray-400 mt-16 py-10 relative overflow-hidden">
            <div class="max-w-6xl mx-auto px-4 sm:px-6 lg:px-8 text-center relative z-10">
                <div class="flex items-center justify-center gap-2 mb-3">
                    <img src="${pfx}img/logo.png" alt="SarapadTool" class="w-8 h-8 rounded-lg" />
                    <span class="font-bold text-white text-lg">SarapadTool</span>
                </div>
                <p class="text-sm mb-4">เครื่องมืออเนกประสงค์ออนไลน์ ใช้งานฟรี ไม่ต้องติดตั้ง</p>
                <div class="flex justify-center mb-6">
                    <button onclick="App.showBugReportModal()" class="text-sm text-gray-300 hover:text-white transition flex items-center gap-2 bg-white/5 px-5 py-2.5 rounded-full border border-white/10 hover:bg-white/10 shadow-sm active:scale-95 group">
                        <i class="fas fa-bug text-red-400 group-hover:animate-bounce"></i> พบปัญหาบอกเราได้ / Report a Bug
                    </button>
                </div>
                <p class="text-xs text-gray-500">&copy; 2026 SarapadTool — All rights reserved. Runs entirely in your browser.</p>
            </div>
        </footer>`;
    }

    // Bug Report
    function showBugReportModal() {
        Swal.fire({
            title: '<div class="flex items-center gap-2 text-blue-600"><i class="fas fa-bug"></i> แจ้งปัญหาการใช้งาน</div>',
            html: `
                <div class="text-left mt-2 space-y-4">
                    <div>
                        <label class="block text-xs font-semibold text-gray-500 uppercase tracking-wider mb-1">หัวข้อปัญหา *</label>
                        <input type="text" id="bug-subject" class="w-full border border-gray-200 rounded-xl px-4 py-2 text-sm focus:border-blue-500 focus:ring-1 focus:ring-blue-500 outline-none transition-all" placeholder="เช่น สแกน QR Code แล้วไม่แสดงผล">
                    </div>
                    <div>
                        <label class="block text-xs font-semibold text-gray-500 uppercase tracking-wider mb-1">ประเภทการแจ้งปัญหา *</label>
                        <select id="bug-type" class="w-full border border-gray-200 rounded-xl px-4 py-2 text-sm focus:border-blue-500 focus:ring-1 focus:ring-blue-500 outline-none transition-all bg-white" onchange="toggleSystemSelect()">
                            <option value="">-- เลือกประเภทปัญหา --</option>
                            <option value="ปัญหาระบบ">ปัญหาระบบ</option>
                            <option value="ปัญหาการใช้งาน">ปัญหาการใช้งาน</option>
                            <option value="ปัญหาอื่นๆ">ปัญหาอื่นๆ</option>
                        </select>
                    </div>
                    <div id="system-selection-container" class="hidden">
                        <label class="block text-xs font-semibold text-gray-500 uppercase tracking-wider mb-1">เลือกระบบที่พบปัญหา (เลือกได้หลายข้อ) *</label>
                        <div class="grid grid-cols-2 gap-2 text-sm" id="bug-systems">
                            <label class="flex items-center gap-2"><input type="checkbox" value="QR Code" class="rounded text-blue-500"> สร้าง QR Code</label>
                            <label class="flex items-center gap-2"><input type="checkbox" value="QR Scanner" class="rounded text-blue-500"> สแกน QR Code</label>
                            <label class="flex items-center gap-2"><input type="checkbox" value="Barcode" class="rounded text-blue-500"> สร้าง Barcode</label>
                            <label class="flex items-center gap-2"><input type="checkbox" value="Barcode Scanner" class="rounded text-blue-500"> สแกน Barcode</label>
                            <label class="flex items-center gap-2"><input type="checkbox" value="URL Shortener" class="rounded text-blue-500"> ย่อลิงก์ (URL)</label>
                            <label class="flex items-center gap-2"><input type="checkbox" value="PDF to Image" class="rounded text-blue-500"> แปลง PDF เป็นรูป</label>
                            <label class="flex items-center gap-2"><input type="checkbox" value="Image Resizer" class="rounded text-blue-500"> ย่อขนาดรูปภาพ</label>
                            <label class="flex items-center gap-2"><input type="checkbox" value="ZIP Extractor" class="rounded text-blue-500"> แตกไฟล์ ZIP</label>
                            <label class="flex items-center gap-2"><input type="checkbox" value="WiFi QR" class="rounded text-blue-500"> WiFi QR</label>
                            <label class="flex items-center gap-2"><input type="checkbox" value="Business Card QR" class="rounded text-blue-500"> นามบัตรออนไลน์</label>
                            <label class="flex items-center gap-2"><input type="checkbox" value="PromptPay QR" class="rounded text-blue-500"> QR พร้อมเพย์</label>
                            <label class="flex items-center gap-2"><input type="checkbox" value="Image to PDF" class="rounded text-blue-500"> แปลงรูปเป็น PDF</label>
                        </div>
                    </div>
                    <div>
                        <label class="block text-xs font-semibold text-gray-500 uppercase tracking-wider mb-1">รายละเอียดปัญหา *</label>
                        <textarea id="bug-details" rows="3" class="w-full border border-gray-200 rounded-xl px-4 py-3 text-sm focus:border-blue-500 focus:ring-1 focus:ring-blue-500 outline-none transition-all resize-none" placeholder="โปรดอธิบายปัญหาที่คุณพบ ปัญหาเกิดขึ้นตอนไหน?"></textarea>
                    </div>
                    <div>
                        <label class="block text-xs font-semibold text-gray-500 uppercase tracking-wider mb-1">ภาพประกอบ (ถ้ามี)</label>
                        <input type="file" id="bug-image" accept="image/*" class="block w-full text-sm text-gray-500 file:mr-4 file:py-2 file:px-4 file:rounded-full file:border-0 file:text-sm file:font-semibold file:bg-blue-50 file:text-blue-700 hover:file:bg-blue-100 transition-all">
                        <p class="mt-1 text-[10px] text-gray-400">รองรับไฟล์ JPG, PNG, GIF ขนาดไม่เกิน 5MB</p>
                    </div>
                </div>
            `,
            showCancelButton: true,
            confirmButtonText: 'ส่งข้อความ',
            cancelButtonText: 'ยกเลิก',
            confirmButtonColor: '#3b82f6',
            cancelButtonColor: '#9ca3af',
            didOpen: () => {
                window.toggleSystemSelect = function () {
                    const type = document.getElementById('bug-type').value;
                    const container = document.getElementById('system-selection-container');
                    if (type === 'ปัญหาระบบ') {
                        container.classList.remove('hidden');
                    } else {
                        container.classList.add('hidden');
                        document.querySelectorAll('#bug-systems input[type=checkbox]').forEach(cb => cb.checked = false);
                    }
                };
            },
            customClass: {
                popup: 'rounded-3xl shadow-xl',
                confirmButton: 'rounded-xl px-6 py-2.5 font-bold',
                cancelButton: 'rounded-xl px-6 py-2.5 font-bold'
            },
            preConfirm: () => {
                const subject = document.getElementById('bug-subject').value.trim();
                const type = document.getElementById('bug-type').value;
                const details = document.getElementById('bug-details').value.trim();
                const imageFile = document.getElementById('bug-image').files[0];

                if (!subject) {
                    Swal.showValidationMessage('กรุณาระบุหัวข้อปัญหา');
                    return false;
                }
                if (!type) {
                    Swal.showValidationMessage('กรุณาเลือกประเภทปัญหา');
                    return false;
                }

                let selectedSystems = '';
                if (type === 'ปัญหาระบบ') {
                    const checked = Array.from(document.querySelectorAll('#bug-systems input[type=checkbox]:checked')).map(cb => cb.value);
                    if (checked.length === 0) {
                        Swal.showValidationMessage('กรุณาเลือกระบบที่พบปัญหาอย่างน้อย 1 รายการ');
                        return false;
                    }
                    selectedSystems = checked.join(', ');
                }

                if (!details) {
                    Swal.showValidationMessage('กรุณาระบุรายละเอียดปัญหา');
                    return false;
                }

                return { subject, type: type + (selectedSystems ? ` (${selectedSystems})` : ''), details, imageFile };
            }
        }).then(async (result) => {
            if (result.isConfirmed) {
                const { subject, type, details, imageFile } = result.value;
                const user = App.Auth.getCurrentUser();

                let image_data = null;
                if (imageFile && imageFile.size <= 1.5 * 1024 * 1024) {
                    image_data = await new Promise((resolve) => {
                        const r = new FileReader();
                        r.onload = () => resolve(r.result);
                        r.onerror = () => resolve(null);
                        r.readAsDataURL(imageFile);
                    });
                }

                Swal.fire({
                    title: 'กำลังส่งข้อมูล...',
                    allowOutsideClick: false,
                    didOpen: () => { Swal.showLoading(); }
                });

                try {
                    const res = await fetch(CONFIG.API_BASE + 'report', {
                        method: 'POST',
                        credentials: 'include',
                        headers: { 'Content-Type': 'application/json' },
                        body: JSON.stringify({
                            action: 'submit_report',
                            subject,
                            problem_type: type,
                            details,
                            user_id: user?.id || null,
                            image_data,
                        })
                    });
                    const data = await res.json();
                    if (data.success) {
                        Swal.fire({
                            icon: 'success',
                            title: 'ส่งข้อความสำเร็จ',
                            text: 'ขอบคุณที่แจ้งปัญหา ทางเราจะตรวจสอบและแก้ไขโดยเร็ว',
                            confirmButtonText: 'ตกลง',
                            confirmButtonColor: '#3b82f6'
                        });
                    } else {
                        Swal.fire('ข้อผิดพลาด', data.message || 'ไม่สามารถส่งข้อมูลได้', 'error');
                    }
                } catch (e) {
                    Swal.fire('ข้อผิดพลาด', 'ไม่สามารถเชื่อมต่อเซิร์ฟเวอร์ได้', 'error');
                }
            }
        });
    }

    // Auto-init stats if page has tool ID
    document.addEventListener('DOMContentLoaded', () => {
        // Map page filename to tool name
        const path = location.pathname.replace(/\.html$/, '');
        let tool = '';
        if (path.endsWith('/qrcode')) tool = 'qrcode';
        else if (path.endsWith('/barcode')) tool = 'barcode';
        else if (path.endsWith('/shorten')) tool = 'shorten';
        else if (path.endsWith('/pdf2img')) tool = 'pdf2img';
        else if (path.endsWith('/resize')) tool = 'resize';
        else if (path.endsWith('/zip')) tool = 'zip';
        else if (path.endsWith('/ytdl')) tool = 'ytdl';
        else if (path.endsWith('/word2pdf')) tool = 'word2pdf';
        else if (path.endsWith('/excel2pdf')) tool = 'excel2pdf';
        else if (path.endsWith('/ppt2pdf')) tool = 'ppt2pdf';

        if (tool) {
            Stats.fetch(tool);
            // Poll for real-time updates every 10s
            setInterval(() => Stats.fetch(tool), 10000);
        }
    });

    // --- History Module (DataTables UI) ---
    const History = {
        toolName: '',

        init(tool) {
            this.toolName = tool;
            this.setupUI();
            this.loadDependencies()
                .catch(() => console.log("History: Dependencies failed, using simple table"))
                .finally(() => this.render());
        },

        setupUI() {
            // Find a suitable container to inject history
            // Usually after the main tool container or inside a specific tab
            // Let's look for .tool-container and append at the bottom
            const container = document.querySelector('.tool-container .bg-white');
            if (container && !document.getElementById('historySection')) {
                const section = document.createElement('div');
                section.id = 'historySection';
                section.className = 'mt-8 border-t border-gray-100 pt-8';
                section.innerHTML = `
                    <div class="bg-white rounded-2xl shadow-sm border border-gray-200 overflow-hidden font-sans">
                        <div class="px-6 py-4 border-b border-gray-100 flex items-center justify-between bg-gray-50/50">
                            <h3 class="font-bold text-gray-800 flex items-center gap-3">
                                <div class="w-8 h-8 rounded-lg bg-blue-100 text-blue-600 flex items-center justify-center">
                                    <i class="fas fa-history text-sm"></i>
                                </div>
                                ประวัติการใช้งานล่าสุด
                            </h3>
                            <button onclick="App.History.render()" class="text-sm text-gray-500 hover:text-blue-600 font-medium transition flex items-center gap-1.5 focus:outline-none" title="รีเฟรช">
                                <i class="fas fa-sync-alt transform hover:rotate-180 transition-transform duration-500" id="histRefBtn"></i> 
                                <span class="hidden sm:inline">รีเฟรช</span>
                            </button>
                        </div>
                        
                        <div class="overflow-x-auto">
                            <table id="historyTable" class="w-full text-sm text-left text-gray-500">
                                <thead class="text-xs text-gray-500 uppercase bg-gray-50/50 border-b border-gray-100">
                                    <tr>
                                        <th class="px-6 py-3 font-semibold tracking-wider">วันที่</th>
                                        <th class="px-6 py-3 font-semibold tracking-wider">รายการ</th>
                                        <th class="px-6 py-3 font-semibold tracking-wider">ชื่อไฟล์</th>
                                        <th class="px-6 py-3 text-center font-semibold tracking-wider">สถานะ</th>
                                        <th class="px-6 py-3 text-right font-semibold tracking-wider">ดาวน์โหลด</th>
                                    </tr>
                                </thead>
                                <tbody id="historyBody" class="divide-y divide-gray-100 bg-white">
                                    <tr><td colspan="5" class="px-6 py-10 text-center text-gray-400 flex flex-col items-center gap-2">
                                        <i class="fas fa-circle-notch fa-spin text-2xl text-blue-200"></i>
                                        <span>กำลังโหลดข้อมูล...</span>
                                    </td></tr>
                                </tbody>
                            </table>
                        </div>
                        <div class="px-6 py-2 bg-gray-50/50 border-t border-gray-100 text-[11px] text-gray-400 flex justify-end">
                            <span class="flex items-center gap-1"><i class="fas fa-clock"></i> ไฟล์จะถูกลบอัตโนมัติเมื่อครบ 24 ชั่วโมง</span>
                        </div>
                    </div>
                `;
                container.appendChild(section);
            }
        },

        async loadDependencies() {
            if (window.jQuery && $.fn.DataTable) return;

            // Load jQuery
            if (!window.jQuery) {
                await this.loadScript('https://code.jquery.com/jquery-3.7.0.min.js');
            }

            // Load DataTables
            if (!$.fn.DataTable) {
                this.loadCSS('https://cdn.datatables.net/1.13.7/css/dataTables.tailwindcss.min.css');
                await this.loadScript('https://cdn.datatables.net/1.13.7/js/jquery.dataTables.min.js');
                await this.loadScript('https://cdn.datatables.net/1.13.7/js/dataTables.tailwindcss.min.js');
            }
        },

        loadScript(src) {
            return new Promise((resolve, reject) => {
                const s = document.createElement('script');
                s.src = src;
                s.onload = resolve;
                s.onerror = reject;
                document.head.appendChild(s);
            });
        },

        loadCSS(href) {
            const l = document.createElement('link');
            l.rel = 'stylesheet';
            l.href = href;
            document.head.appendChild(l);
        },

        async render() {
            if (!this.toolName) return;

            try {
                // Fetch history
                const res = await FileTracker.getHistory({ limit: 50, tool: this.toolName });
                let data = res.success ? res.files : [];

                // Keep max 50 on display (already limited by API to 50 or 100, but ensuring 50 here)
                if (data.length > 50) data = data.slice(0, 50);

                if (window.jQuery && $.fn.DataTable && $.fn.DataTable.isDataTable('#historyTable')) {
                    $('#historyTable').DataTable().destroy();
                }

                const tbody = document.getElementById('historyBody');
                if (data.length === 0) {
                    tbody.innerHTML = '<tr><td colspan="5" class="px-6 py-10 text-center text-gray-400"><i class="far fa-folder-open text-3xl mb-2 text-gray-300 block"></i>ยังไม่มีประวัติการใช้งาน</td></tr>';
                    return;
                }

                tbody.innerHTML = data.map(item => {
                    const statusHtml = this.formatStatus(item);
                    return `
                        <tr class="hover:bg-blue-50/30 transition-colors">
                            <td class="px-6 py-4 whitespace-nowrap text-gray-600">${item.created_at || item.uploaded_at}</td>
                            <td class="px-6 py-4 font-medium text-gray-800">${item.tool_name}</td>
                            <td class="px-6 py-4 text-gray-600 max-w-xs truncate" title="${item.original_filename}">${item.original_filename}</td>
                            <td class="px-6 py-4 text-center">${statusHtml}</td>
                            <td class="px-6 py-4 text-right">${this.renderActionBtn(item)}</td>
                        </tr>
                    `;
                }).join('');

                // init DataTables if available
                if (window.jQuery && $.fn.DataTable) {
                    $('#historyTable').DataTable({
                        paging: data.length > 5,
                        searching: false,
                        ordering: false,
                        info: false,
                        lengthChange: false,
                        pageLength: 5,
                        destroy: true, // explicit destroy for safety
                        dom: 't<"flex items-center justify-between px-6 py-3 bg-white border-t border-gray-100"p>',
                        language: {
                            emptyTable: "ไม่มีข้อมูล",
                            paginate: {
                                previous: '<i class="fas fa-chevron-left text-xs"></i>',
                                next: '<i class="fas fa-chevron-right text-xs"></i>'
                            }
                        }
                    });
                }

            } catch (e) {
                console.error("History render error", e);
            }
        },

        formatStatus(item) {
            if (item.status === 'deleted' || item.status === 'expired') {
                return '<span class="bg-gray-100 text-gray-600 text-xs font-semibold px-2.5 py-0.5 rounded-full">หมดอายุ</span>';
            }
            if (item.status === 'downloaded') {
                return '<span class="bg-green-100 text-green-700 text-xs font-semibold px-2.5 py-0.5 rounded-full">สำเร็จ</span>';
            }
            return '<span class="bg-blue-100 text-blue-700 text-xs font-semibold px-2.5 py-0.5 rounded-full">กำลังดำเนินการ</span>';
        },

        renderActionBtn(item) {
            if (item.status === 'deleted' || item.status === 'expired') {
                return '<button class="text-gray-300 cursor-not-allowed"><i class="fas fa-download"></i></button>';
            }
            // If output_path exists and not deleted/expired, allow download
            if (item.output_path) {
                // If path starts with 'uploads/', use it directly. If relative, prepend api/../uploads/ or just uploads/
                // Assuming output_path is relative to webroot or 'uploads/'
                let path = item.output_path;
                if (!path.startsWith('http') && !path.startsWith('/')) {
                    // Clean path
                    path = path.replace(/^\.\.\//, ''); // remove ../
                    if (!path.startsWith('uploads/')) path = 'uploads/' + path;
                    // Add prefix
                    path = CONFIG.PREFIX + path;
                }
                const filename = item.output_filename || 'download';
                return `<a href="${path}" download="${filename}" class="text-blue-600 hover:text-blue-800 font-bold text-sm bg-blue-50 hover:bg-blue-100 py-1 px-3 rounded-lg transition"><i class="fas fa-download mr-1"></i> โหลด</a>`;
            }
            return '-';
        }
    };

    // Update FileTracker to support client-side file upload for history
    FileTracker.trackClientFile = async function (toolName, blob, filename) {
        try {
            const trackRes = await this.trackFile({
                tool: toolName,
                originalFilename: filename,
                fileSize: blob.size,
                outputFilename: filename,
                outputSize: blob.size,
            });
            if (trackRes) {
                await this.markDownloaded({ fileId: trackRes });
                if (App.History && App.History.toolName === toolName) {
                    App.History.render();
                }
            }
            return trackRes;
        } catch (e) { console.warn("Track client file error", e); }
        return null;
    };

    // Public API
    return { Auth, Usage, Logs, ShortURL, FileTracker, Stats, History, CONFIG, formatBytes, renderNavbar, renderFooter, showBugReportModal, setBaseUrl };

})();

