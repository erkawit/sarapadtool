<?php
header('Content-Type: application/json');
$fontDir = __DIR__ . '/../fonts/';

if (!is_dir($fontDir)) {
    echo json_encode(['success' => false, 'message' => 'Fonts directory not found']);
    exit;
}

$files = scandir($fontDir);
$fonts = [];

foreach ($files as $file) {
    if ($file === '.' || $file === '..')
        continue;

    $ext = strtolower(pathinfo($file, PATHINFO_EXTENSION));
    if (in_array($ext, ['ttf', 'otf', 'woff', 'woff2'])) {
        $name = pathinfo($file, PATHINFO_FILENAME);
        // URL relative to web root (assuming api/ is one level deep)
        // script is at /sarapadtool/api/list_fonts.php
        // fonts are at /sarapadtool/fonts/
        // URL from frontend perspective would be 'fonts/'

        $fonts[] = [
            'name' => $name,
            'file' => $file,
            'url' => 'fonts/' . $file
        ];
    }
}

echo json_encode(['success' => true, 'fonts' => $fonts]);
