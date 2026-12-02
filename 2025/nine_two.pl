#!/usr/bin/perl

use strict;
use warnings;

use Math::Polygon;

my @tiles;
my @red_tiles;

sub startEnd
{
    my ($a, $b) = @_;

    if ($a < $b) {
        return ($a + 1, $b - 1);
    }

    return ($b + 1, $a - 1);
}

my $first;
my $previous;
while (my $line = <>) {
    if ($line =~ /(\d+),(\d+)/) {
        my $x = $1;
        my $y = $2;
        push(@red_tiles, ($x, $y));
    }
}

my $polygon = Math::Polygon->new(points => \@red_tiles);

my $max_area = 0;
foreach my $start (0 .. $#red_tiles) {
    INNER:
    foreach my $end ($start+1 .. $#red_tiles) {
        my $start_tile = $red_tiles[$start];
        my $end_tile = $red_tiles[$end];
        my $col_delta = abs($$end_tile[0] - $$start_tile[0]) + 1;
        my $row_delta = abs($$end_tile[1] - $$start_tile[1]) + 1;

        my $area = $col_delta * $row_delta;
        if ($area > $max_area) {
            if ($)
            if ($$start_tile[1] == $$end_tile[1]) {
                my $row = $$start_tile[1];

                my ($colStart, $colEnd) = startEnd($$start_tile[0], $$end_tile[0]);
                foreach my $col ($colStart .. $colEnd) {
                    unless (defined($tiles[$col][$row])) {
                        next INNER;
                    }
                }
            }
            else {
                my $col = $$start_tile[0];

                my ($rowStart, $rowEnd) = startEnd($$start_tile[1], $$end_tile[1]); 
                foreach my $row ($rowStart .. $rowEnd) {
                    unless (defined($tiles[$col][$row])) {
                        next INNER;
                    }
                }
            }

            $max_area = $area;
        }
    }
}

print "Max: $max_area\n";
