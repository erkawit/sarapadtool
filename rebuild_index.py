import re

with open(r'c:\xampp\htdocs\sarapadtool\index.html', 'r', encoding='utf-8') as f:
    content = f.read()

# Find the tools section boundaries
# Start: after guestAlert div, look for <!-- Tools by Category --> or <!-- Tools Grid -->
tools_marker = '<!-- Tools by Category -->'
if tools_marker not in content:
    tools_marker = '<!-- Tools Grid -->'

start_idx = content.find(tools_marker)
# End: just before <!-- Activity Logs
end_marker = '<!-- Activity Logs for logged-in user -->'
end_idx = content.find(end_marker)

# Go back to find the closing of the grid div right before Activity Logs
# We need to find the content between the tools section and activity logs
pre_content = content[:start_idx]
post_content = content[end_idx:]

# Extract the middle section that contains all tool cards
middle = content[start_idx:end_idx]

# Parse out individual card blocks using regex
# Each card starts with <!-- CardName --> and is an <a> tag
# Some cards are commented out (like Local Scanner)
card_pattern = re.compile(
    r'(                <!-- (.+?) -->\s*\n'
    r'                <a .+?</a>)',
    re.DOTALL
)

cards = {}
for m in card_pattern.finditer(middle):
    full_html = m.group(1)
    label = m.group(2)
    cards[label] = full_html
    print(f"Found card: {label}")

# Also find commented out cards
commented_pattern = re.compile(
    r'(                <!-- (<a .+?</a>) -->)',
    re.DOTALL
)

# Also capture the commented out YouTube block  
commented_yt = re.compile(
    r'(                <!-- <a href="ytdl".+?</a> -->)',
    re.DOTALL
)
for m in commented_yt.finditer(middle):
    cards['_commented_ytdl'] = m.group(1)
    print("Found commented: _commented_ytdl")

# Also capture commented Local Scanner
commented_scanner = re.compile(
    r'(                <!-- Local Scanner \(USB\) -->\s*<!-- <a .+?</a> -->)',
    re.DOTALL
)
for m in commented_scanner.finditer(middle):
    cards['_commented_scanner'] = m.group(1)
    print("Found commented: _commented_scanner")

# Define categories
categories = [
    {
        'title': 'PDF',
        'icon': 'fas fa-file-pdf',
        'desc': 'เครื่องมือจัดการไฟล์ PDF ทุกรูปแบบ',
        'gradient': 'from-red-500 to-rose-600',
        'shadow': 'red',
        'cards': [
            'PDF to Image', 'PDF Editor', 'PDF Compress', 'PDF Merge/Split',
            'PDF Watermark', 'PDF Unlock', 'Document Scanner', 'JPG to PDF',
            'PDF Upsize (Members Only)', 'PDF DPI Changer (Members Only)',
            'Remove Watermark PDF (Members Only)', 'PDF Upgrade (Members Only)'
        ]
    },
    {
        'title': 'Media',
        'icon': 'fas fa-photo-video',
        'desc': 'จัดการรูปภาพ วิดีโอ และเสียง',
        'gradient': 'from-violet-500 to-purple-600',
        'shadow': 'violet',
        'cards': [
            'Resize Image', 'Video to Audio', 'YouTube Downloader',
            'Remove Watermark Image (Members Only)', 'Remove Watermark VDO (Members Only)'
        ]
    },
    {
        'title': 'Barcode',
        'icon': 'fas fa-barcode',
        'desc': 'สร้างและสแกน Barcode',
        'gradient': 'from-green-500 to-emerald-600',
        'shadow': 'green',
        'cards': ['Barcode', 'Barcode Scanner']
    },
    {
        'title': 'QR Code',
        'icon': 'fas fa-qrcode',
        'desc': 'สร้างและสแกน QR Code',
        'gradient': 'from-blue-500 to-indigo-600',
        'shadow': 'blue',
        'cards': ['QR Code', 'QR Scanner']
    },
    {
        'title': 'Convert',
        'icon': 'fas fa-exchange-alt',
        'desc': 'แปลงไฟล์เอกสารเป็น PDF',
        'gradient': 'from-orange-500 to-amber-600',
        'shadow': 'orange',
        'cards': ['Word to PDF', 'Excel to PDF', 'PowerPoint to PDF']
    },
    {
        'title': 'อื่นๆ',
        'icon': 'fas fa-ellipsis-h',
        'desc': 'เครื่องมือเสริมอื่นๆ',
        'gradient': 'from-gray-500 to-slate-600',
        'shadow': 'gray',
        'cards': ['URL Shortener', 'Zip']
    }
]

# Build new section
indent = '            '
new_section = f'{indent}<!-- Tools by Category -->\n'

for cat in categories:
    new_section += f'\n{indent}<!-- Category: {cat["title"]} -->\n'
    new_section += f'{indent}<div class="mb-10 category-section" data-category="cat-{cat["title"].lower().replace(" ", "-")}">\n'
    new_section += f'{indent}    <div class="flex items-center gap-3 mb-5">\n'
    new_section += f'{indent}        <div class="w-10 h-10 bg-gradient-to-br {cat["gradient"]} text-white rounded-xl flex items-center justify-center text-lg shadow-lg shadow-{cat["shadow"]}-500/20">\n'
    new_section += f'{indent}            <i class="{cat["icon"]}"></i>\n'
    new_section += f'{indent}        </div>\n'
    new_section += f'{indent}        <div>\n'
    new_section += f'{indent}            <h2 class="text-xl font-bold text-gray-800">{cat["title"]}</h2>\n'
    new_section += f'{indent}            <p class="text-xs text-gray-400">{cat["desc"]}</p>\n'
    new_section += f'{indent}        </div>\n'
    new_section += f'{indent}    </div>\n'
    new_section += f'{indent}    <div class="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-6">\n'
    
    for card_label in cat['cards']:
        if card_label in cards:
            new_section += '\n' + cards[card_label] + '\n'
        else:
            print(f"WARNING: Card not found: {card_label}")
    
    new_section += f'\n{indent}    </div>\n'
    new_section += f'{indent}</div>\n'

# Add commented out cards at the end if needed
if '_commented_ytdl' in cards:
    new_section += '\n' + cards['_commented_ytdl'] + '\n'
if '_commented_scanner' in cards:
    new_section += '\n' + cards['_commented_scanner'] + '\n'

new_section += '\n'

# Reconstruct
final = pre_content + new_section + '            ' + post_content

with open(r'c:\xampp\htdocs\sarapadtool\index.html', 'w', encoding='utf-8') as f:
    f.write(final)

print("\n=== SUCCESS: File updated with categories! ===")
