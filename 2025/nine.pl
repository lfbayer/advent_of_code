#!/usr/bin/perl

use strict;
use warnings;

my @red_tiles;

while (my $line = <>) {
    if ($line =~ /(\d+),(\d+)/) {
        push(@red_tiles, {row => $2, col => $1});
    }
}

my $max_area = 0;
foreach my $start (0 .. $#red_tiles) {
    foreach my $end ($start+1 .. $#red_tiles) {
        my $start_tile = $red_tiles[$start];
        my $end_tile = $red_tiles[$end];
        my $col_delta = abs($end_tile->{col} - $start_tile->{col}) + 1;
        my $row_delta = abs($end_tile->{row} - $start_tile->{row}) + 1;

        my $area = $col_delta * $row_delta;
        if ($area > $max_area) {
            $max_area = $area;
        }
    }
}

print "Max: $max_area\n";
