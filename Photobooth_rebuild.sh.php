#!/usr/bin/env php -q
<?php
/**
* Photo Booth Plist Rebuilder / Repair
* @author Jesse G. Donat <donatj@gmail.com> http://donatstudios.com
* @license http://opensource.org/licenses/mit-license.php
*/
# Update this path with your username

$library_path = getenv('HOME') . '/Pictures/Photo Booth Library/';

if( !is_dir($library_path) ) {
	echo 'Failed to locate ' . $library_path;
	die(1);
}

$photos = scandir($library_path . 'Pictures');

// Timezone makes zero difference in comparison - just need to set it to prevent PHP from barking.
date_default_timezone_set('America/Chicago');

const REG_A = '/(Photo|Movie) (?P<index>[0-9]+)\.(jpg|mov)/';
const REG_B = '/(Photo|Movie) on (?P<date>[0-9]+-[0-9]+-[0-9]+) at (?P<time>[0-9]+\.[0-9]+)( #)*(?P<index>[0-9]+)*\.(jpg|mov)/';
const REG_C = '/(Photo|Movie) on (?P<date>[0-9]+-[0-9]+-[0-9]+) at (?P<time>[0-9]+\.[0-9]+ (AM|PM))( #)*(?P<index>[0-9]+)*\.(jpg|mov)/';

$photos = array_filter($photos, function($file){ 
	return $file[0] !== '.';
});

usort($photos, function( $a, $b ){
	preg_match(REG_A, $a, $a_match) || 
		preg_match(REG_B, $a, $a_match) || 
		preg_match(REG_C, $a, $a_match);
		
	preg_match(REG_A, $b, $b_match) || 
		preg_match(REG_B, $b, $b_match) || 
		preg_match(REG_C, $b, $b_match);

	if( !isset($a_match['date']) && !isset($b_match['date']) ) {
		return $a_match['index'] < $b_match['index'] ? -1 : 1;
	}

	if( !isset($a_match['date']) ) {
		return -1;
	}

	if( !isset($b_match['date']) ) {
		return 1;
	}

	$a_match['date'] = str_replace('-','/',$a_match['date']);
	$a_match['time'] = str_replace('.',':',$a_match['time']);
	$b_match['date'] = str_replace('-','/',$b_match['date']);
	$b_match['time'] = str_replace('.',':',$b_match['time']);
	$a_time          = strtotime($a_match['date'] . ' ' . $a_match['time']);
	$b_time          = strtotime($b_match['date'] . ' ' . $b_match['time']);

	return $a_time == $b_time ? ( $a_match['index'] < $b_match['index'] ? -1 : 1 ) : ( $a_time < $b_time  ? -1 : 1 );
});

$xml = 
'<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<array>
';

foreach( $photos as $filename ) {
	if( $filename[0] !== '.' && is_file($library_path . 'Pictures/' . $filename ) ) {
		$xml .= "\t<string>".htmlentities($filename)."</string>" . PHP_EOL;
	}
}

$xml .= '</array>
</plist>';

if(file_exists( $library_path . 'Recents.plist' )) {
	rename( $library_path . 'Recents.plist', $library_path . 'Recents.plist.bk.' . time() );
}

file_put_contents( $library_path . 'Recents.plist', $xml );

echo PHP_EOL . "\033[0;32mFinished Successfully!\033[0m" . PHP_EOL . PHP_EOL;
