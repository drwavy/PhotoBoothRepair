#!/bin/zsh

# 1. Setup our shell variables
LIBRARY_PATH="$HOME/Pictures/Photo Booth Library/"
PLIST_FILE="${LIBRARY_PATH}Recents.plist"

echo "Looking for Photo Booth Library..."

# 2. Check if the directory exists using native shell logic
if [[ ! -d "$LIBRARY_PATH" ]]; then
    echo "Error: Failed to locate $LIBRARY_PATH"
    exit 1
fi

echo "Scanning and sorting photos (this may take a second)..."

# 3. Use a Heredoc (<< 'EOF') to securely run the complex sorting in PHP
/usr/bin/env php << 'EOF'
<?php
$libraryPath = getenv('HOME') . '/Pictures/Photo Booth Library/';
$photos = scandir($libraryPath . 'Pictures');
date_default_timezone_set('America/Chicago');

const REG_A = '/(Photo|Movie) (?P<index>[0-9]+)\.(jpg|mov)/';
const REG_B = '/(Photo|Movie) on (?P<date>[0-9]+-[0-9]+-[0-9]+) at (?P<time>[0-9]+\.[0-9]+)( #)*(?P<index>[0-9]+)*\.(jpg|mov)/';
const REG_C = '/(Photo|Movie) on (?P<date>[0-9]+-[0-9]+-[0-9]+) at (?P<time>[0-9]+\.[0-9]+ (AM|PM))( #)*(?P<index>[0-9]+)*\.(jpg|mov)/';

$photos = array_filter($photos, function($file){ 
	return $file[0] !== '.';
});

usort($photos, function( $a, $b ){
	preg_match(REG_A, $a, $a_match) || preg_match(REG_B, $a, $a_match) || preg_match(REG_C, $a, $a_match);
	preg_match(REG_A, $b, $b_match) || preg_match(REG_B, $b, $b_match) || preg_match(REG_C, $b, $b_match);

	$a_index = $a_match['index'] ?? 0;
	$b_index = $b_match['index'] ?? 0;

	if( !isset($a_match['date']) && !isset($b_match['date']) ) return $a_index < $b_index ? -1 : 1;
	if( !isset($a_match['date']) ) return -1;
	if( !isset($b_match['date']) ) return 1;

	$a_match['date'] = str_replace('-','/',$a_match['date']);
	$a_match['time'] = str_replace('.',':',$a_match['time']);
	$b_match['date'] = str_replace('-','/',$b_match['date']);
	$b_match['time'] = str_replace('.',':',$b_match['time']);
	$a_time          = strtotime($a_match['date'] . ' ' . $a_match['time']);
	$b_time          = strtotime($b_match['date'] . ' ' . $b_match['time']);

	return $a_time == $b_time ? ( $a_index < $b_index ? -1 : 1 ) : ( $a_time < $b_time  ? -1 : 1 );
});

$xml = '<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<array>
';

foreach( $photos as $filename ) {
	if( $filename[0] !== '.' && is_file($libraryPath . 'Pictures/' . $filename ) ) {
		$xml .= "\t<string>".htmlentities($filename)."</string>\n";
	}
}
$xml .= '</array>
</plist>';

if(file_exists( $libraryPath . 'Recents.plist' )) {
	rename( $libraryPath . 'Recents.plist', $libraryPath . 'Recents.plist.bk.' . time() );
}
file_put_contents( $libraryPath . 'Recents.plist', $xml );
?>
EOF

# 4. Print native shell success message (with green color formatting)
echo "\033[0;32mRecents.plist Rebuilt Successfully!\033[0m\n"