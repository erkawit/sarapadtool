document.addEventListener('DOMContentLoaded', () => {
    let currentUser = null;

    // UI Elements
    const form = document.getElementById('downloadForm');
    const urlInput = document.getElementById('url');
    const formatRadios = document.querySelectorAll('input[name="format"]');
    const qualitySelect = document.getElementById('quality');
    const pasteBtn = document.getElementById('pasteBtn');
    const qualityLabel = document.querySelector('label[for="quality"]'); // To change label text if needed

    // Format Change Handler
    formatRadios.forEach(radio => {
        radio.addEventListener('change', (e) => {
            updateQualityOptions(e.target.value);
        });
    });

    // Paste Button Handler
    if (pasteBtn) {
        pasteBtn.addEventListener('click', async () => {
            try {
                const text = await navigator.clipboard.readText();
                urlInput.value = text;
                // Trigger animation or focus
                urlInput.focus();
                Swal.fire({
                    toast: true,
                    position: 'top-end',
                    icon: 'success',
                    title: 'วางลิงก์เรียบร้อย',
                    showConfirmButton: false,
                    timer: 1500,
                    background: '#1E1E1E',
                    color: '#fff'
                });
            } catch (err) {
                console.error('Failed to read clipboard', err);
                Swal.fire({
                    toast: true,
                    position: 'top-end',
                    icon: 'info',
                    title: 'กรุณากด Ctrl+V เพื่อวางลิงก์',
                    showConfirmButton: false,
                    timer: 2000,
                    background: '#1E1E1E',
                    color: '#fff'
                });
            }
        });
    }

    // Generate unique ID
    function generateUUID() {
        return 'xxxxxxxx-xxxx-4xxx-yxxx-xxxxxxxxxxxx'.replace(/[xy]/g, function (c) {
            var r = Math.random() * 16 | 0, v = c == 'x' ? r : (r & 0x3 | 0x8);
            return v.toString(16);
        });
    }

    // Form Submit Handler
    form.addEventListener('submit', async (e) => {
        e.preventDefault();

        const url = urlInput.value.trim();
        if (!url) {
            Swal.fire({
                icon: 'warning',
                title: 'กรุณาระบุลิงก์',
                text: 'โปรดวางลิงก์ YouTube ที่ต้องการดาวน์โหลด',
                background: '#1E1E1E',
                color: '#fff',
                confirmButtonColor: '#3EA6FF'
            });
            return;
        }

        // Get select format
        const format = document.querySelector('input[name="format"]:checked').value;
        const quality = qualitySelect.value;
        const processId = generateUUID(); // Unique ID for progress tracking

        // Show Progress Modal
        let progressInterval;
        Swal.fire({
            title: 'กำลังดาวน์โหลด...',
            html: `
                <div class="mb-2 text-gray-300 text-sm" id="progressText">เริ่มต้นการดาวน์โหลด...</div>
                <div class="w-full bg-gray-700 rounded-full h-4 mb-4 overflow-hidden relative">
                    <div id="progressBar" class="bg-gradient-to-r from-red-600 to-red-500 h-4 rounded-full transition-all duration-300" style="width: 0%"></div>
                </div>
                <div class="text-xs text-gray-500">อาจใช้เวลาสักครู่ขึ้นอยู่กับขนาดไฟล์</div>
            `,
            allowOutsideClick: false,
            showConfirmButton: false,
            background: '#1E1E1E',
            color: '#fff',
            didOpen: () => {
                // Start polling progress
                progressInterval = setInterval(async () => {
                    try {
                        const res = await fetch(`api/get_progress.php?id=${processId}`);
                        const data = await res.json();

                        const progressBar = document.getElementById('progressBar');
                        const progressText = document.getElementById('progressText');

                        if (progressBar && progressText) {
                            const percent = data.progress || 0;
                            progressBar.style.width = `${percent}%`;

                            if (data.status === 'processing') {
                                progressText.innerText = 'กำลังประมวลผลไฟล์... (99%)';
                                progressBar.style.width = '99%';
                            } else if (data.status === 'starting download') {
                                progressText.innerText = 'กำลังเริ่มดาวน์โหลด...';
                            } else if (percent > 0) {
                                progressText.innerText = `ดาวน์โหลดแล้ว ${percent}%`;
                            }
                        }
                    } catch (err) {
                        console.error('Progress poll error', err);
                    }
                }, 1000);
            }
        });

        try {
            const formData = new FormData();
            formData.append('url', url);
            formData.append('format', format);
            formData.append('quality', quality);
            formData.append('id', processId);

            const response = await fetch('api/download.php', {
                method: 'POST',
                body: formData
            });

            clearInterval(progressInterval); // Stop polling

            const data = await response.json();

            if (data.success) {
                Swal.fire({
                    icon: 'success',
                    title: 'เสร็จสิ้น!',
                    html: `
                        <p class="text-gray-300 mb-4">${data.video_title || data.filename}</p>
                        <div class="flex flex-col gap-3">
                            <a href="${data.download_url}" download class="bg-green-600 hover:bg-green-700 text-white px-6 py-3 rounded-lg font-bold shadow-lg transition flex items-center justify-center gap-2">
                                <i class="fa-solid fa-download"></i> ดาวน์โหลดไฟล์
                            </a>
                            <button onclick="window.location.reload()" class="text-gray-500 hover:text-white text-sm underline mt-2">ดาวน์โหลดไฟล์อื่น</button>
                        </div>
                    `,
                    showConfirmButton: false, // Use custom button in html
                    background: '#1E1E1E',
                    color: '#fff'
                });
            } else {
                // Pass full data object to catch block to show debug info
                throw data;
            }

        } catch (error) {
            clearInterval(progressInterval); // Stop polling on error
            console.error(error);

            let errorMessage = error.message || 'เกิดข้อผิดพลาดในการดาวน์โหลด';
            let debugInfo = error.debug || '';
            let command = error.command || '';

            // If error is a standard Error object (e.g. network error), use its message
            if (error instanceof Error) {
                errorMessage = error.message;
            }

            let htmlContent = `<div class="text-red-400 mb-2">${errorMessage}</div>`;

            if (command) {
                htmlContent += `
                    <div class="mt-4 text-left">
                        <p class="text-xs text-gray-500 mb-1">Command:</p>
                        <div class="w-full bg-black text-xs text-yellow-400 p-2 rounded border border-gray-700 font-mono overflow-x-auto whitespace-nowrap mb-2">${command}</div>
                    </div>
                `;
            }

            if (debugInfo) {
                htmlContent += `
                    <div class="mt-2 text-left">
                        <p class="text-xs text-gray-500 mb-1">Debug Info:</p>
                        <textarea class="w-full h-32 bg-black text-xs text-green-400 p-2 rounded border border-gray-700 font-mono" readonly>${debugInfo}</textarea>
                    </div>
                `;
            }

            Swal.fire({
                icon: 'error',
                title: 'เกิดข้อผิดพลาด',
                html: htmlContent,
                background: '#1E1E1E',
                color: '#fff',
                confirmButtonColor: '#d33'
            });
        }
    });

    // Function to update quality options based on format
    function updateQualityOptions(format) {
        qualitySelect.innerHTML = '';

        let limits = null;

        // Logic:
        // 1. If we have currentUser, try to use their limits.
        // 2. If currentUser has NO limits set (null/empty), we might assume defaults (all allowed) OR no access.
        //    Based on admin_users logic: "If can_use_ytdl=1 AND no limits set, default to ALL Checked".
        //    So here, if no limits found but user exists, we assume ALL allowed? Or check can_use_ytdl?

        if (currentUser) {
            if (currentUser.ytdl_limits) {
                if (typeof currentUser.ytdl_limits === 'string') {
                    try { limits = JSON.parse(currentUser.ytdl_limits); } catch (e) { }
                } else {
                    limits = currentUser.ytdl_limits;
                }
            } else if (currentUser.can_use_ytdl == 1) {
                // User allowed but no specific limits -> Allow ALL
                limits = {
                    video: ["3", "2", "1", "0"],
                    audio: ["2", "1", "0"]
                };
            } else {
                // User NOT allowed -> Allow NONE
                limits = { video: [], audio: [] };
            }
        } else {
            // No user logged in yet (or guest). 
            // Default to showing all options initially, or maybe none?
            // Let's show all for now, assuming server-side auth will block later if needed, 
            // or maybe we want to hide everything until loaded.
            // Given the flow, let's default to ALL so UI looks populated, then restrict when data arrives.
            limits = {
                video: ["3", "2", "1", "0"],
                audio: ["2", "1", "0"]
            };
        }

        if (format === 'audio') {
            const audioOptions = [
                { val: '320', text: 'High Quality (320kbps)', level: 2 },
                { val: '192', text: 'Standard (192kbps)', level: 1 },
                { val: '128', text: 'Low (128kbps)', level: 0 }
            ];
            audioOptions.forEach(opt => {
                // If limits exist, check if this level is allowed.
                if (limits && limits.audio && !limits.audio.includes(String(opt.level))) {
                    return;
                }
                const option = document.createElement('option');
                option.value = opt.val;
                option.textContent = opt.text;
                qualitySelect.appendChild(option);
            });
        } else {
            const videoOptions = [
                { val: 'best', text: 'Best Available (Max Resolution)', level: 3 },
                { val: '1080', text: '1080p Full HD', level: 2 },
                { val: '720', text: '720p HD', level: 1 },
                { val: '480', text: '480p SD', level: 0 }
            ];
            videoOptions.forEach(opt => {
                if (limits && limits.video && !limits.video.includes(String(opt.level))) {
                    return;
                }
                const option = document.createElement('option');
                option.value = opt.val;
                option.textContent = opt.text;
                qualitySelect.appendChild(option);
            });
        }

        // If no options, maybe show empty or message?
        if (qualitySelect.options.length === 0) {
            const option = document.createElement('option');
            option.text = "No options available for your plan";
            qualitySelect.appendChild(option);
        }
    }
    // Fetch User Info & History on Load
    fetchUserInfo();

    async function fetchUserInfo() {
        try {
            const res = await fetch('api/user_info.php');
            const data = await res.json();

            if (data.logged_in) {
                // Show User Profile
                const userProfile = document.getElementById('userProfile');
                const userAvatar = document.getElementById('userAvatar');
                const userName = document.getElementById('userName');

                if (userProfile && data.user) {
                    currentUser = data.user; // Store global

                    userProfile.classList.remove('hidden');
                    // Check if avatar is URL or path
                    let avatarSrc = data.user.avatar;
                    if (avatarSrc && !avatarSrc.startsWith('http')) {
                        // Assuming avatar path is stored relative to sarapadtool root, e.g. "uploads/xyz.jpg"
                        // Since we are in sarapadtool/youtube-download/, we need "../"
                        avatarSrc = '../' + avatarSrc;
                    }

                    userAvatar.src = avatarSrc || 'https://ui-avatars.com/api/?name=' + encodeURIComponent(data.user.full_name) + '&background=random';
                    userName.textContent = data.user.full_name || data.user.username;

                    // Trigger initial quality update based on default format (usually video or whatever is checked)
                    const currentFormat = document.querySelector('input[name="format"]:checked').value;
                    updateQualityOptions(currentFormat);
                }

                // Show History
                const historySection = document.getElementById('historySection');
                const historyTableBody = document.getElementById('historyTableBody');
                const historyEmpty = document.getElementById('historyEmpty');

                if (historySection && data.history) {
                    historySection.classList.remove('hidden');

                    if (data.history.length > 0) {
                        historyTableBody.innerHTML = '';
                        data.history.forEach(item => {
                            // Format date
                            const date = new Date(item.created_at).toLocaleString('th-TH');

                            const row = document.createElement('tr');
                            row.className = 'border-b border-gray-800 hover:bg-gray-800/30 transition';
                            row.innerHTML = `
                                <td class="p-4">
                                    <div class="font-medium text-white truncate max-w-[200px]" title="${item.video_title}">${item.video_title}</div>
                                    <div class="text-xs text-gray-500 truncate max-w-[150px]">${item.file_name}</div>
                                </td>
                                <td class="p-4">
                                    <span class="px-2 py-1 rounded text-xs bg-gray-700 text-gray-300 border border-gray-600">${item.file_type}</span>
                                    <span class="text-xs text-gray-400 ml-2">${item.resolution || '-'}</span>
                                </td>
                                <td class="p-4 text-xs text-gray-400">
                                    ${date}
                                </td>
                                <td class="p-4 text-center">
                                    <button onclick="window.downloadAgain('${item.youtube_url}')" class="text-accent hover:text-white transition" title="ดาวน์โหลดอีกครั้ง">
                                        <i class="fa-solid fa-cloud-arrow-down text-lg"></i>
                                    </button>
                                </td>
                            `;
                            historyTableBody.appendChild(row);
                        });
                        if (historyEmpty) historyEmpty.classList.add('hidden');
                    } else {
                        if (historyEmpty) historyEmpty.classList.remove('hidden');
                    }
                }
            }
        } catch (e) {
            console.error('Failed to fetch user info', e);
        }
    }

    // Global function for downloadAgain button
    window.downloadAgain = (url) => {
        const urlInput = document.getElementById('url');
        if (urlInput) {
            urlInput.value = url;
            urlInput.focus();
            // Scroll to input
            const formCard = document.querySelector('form');
            if (formCard) formCard.scrollIntoView({ behavior: 'smooth', block: 'center' });

            // Optional: visual feedback
            Swal.fire({
                toast: true,
                position: 'top-end',
                icon: 'info',
                title: 'พร้อมดาวน์โหลดอีกครั้ง',
                showConfirmButton: false,
                timer: 1500,
                background: '#1E1E1E',
                color: '#fff'
            });
        }
    };
});
