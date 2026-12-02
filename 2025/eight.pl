#!/usr/bin/perl

use strict;
use warnings;

my @coords;
while (my $line = <>) {
    my ($x, $y, $z) = $line =~ /(\d+),(\d+),(\d+)/;

    my $coord = {x => $x, y => $y, z => $z};

    print to_string($coord), "\n";

    push(@coords, $coord);
}

sub to_string {
    my ($coord) = @_;
    return "(" . $coord->{x} . ", " . $coord->{y} . ", " . $coord->{z} . ")";
}

sub distance {
    my ($a, $b) = @_;

    return ($a->{x} - $b->{x})**2 + ($a->{y} - $b->{y})**2 + ($a->{z} - $b->{z})**2;
}

my $seen;
my @pairs;

my $length = scalar(@coords);
foreach my $a (@coords) {
    foreach my $b (@coords) {
        next if ($a == $b);

        my $keyA = to_string($a) . to_string($b);
        next if (defined($seen->{$keyA}));

        my $keyB = to_string($b) . to_string($a);
        $seen->{$keyA} = 1;
        $seen->{$keyB} = 1;

        my $distance = distance($a, $b);

        my $pair = {a => $a, b => $b, distance => $distance};
        push(@pairs, $pair);
    }
}

my @closest_pairs = sort {$a->{distance} <=> $b->{distance}} @pairs;

# my $max_pairs = 1000;
my $multiply_count = 3;
# @closest_pairs = @closest_pairs[0 .. ($max_pairs-1)];

foreach my $p (@closest_pairs) {
    print to_string($p->{a}), " and ", to_string($p->{b}), " <> ", $p->{distance}, "\n";
}

my $circuit_counts;

sub circuit_for_node
{
    my ($node) = @_;

    foreach my $other (@closest_pairs) {
        if (defined($other->{circuit_id}) && ($other->{a} == $node || $other->{b} == $node)) {
            return $other->{circuit_id};
        }
    }

    return -1;
}

my $last_merge;

my $next_circuit_id = 0;
OUTER:
foreach my $p (@closest_pairs) {
    print "Pair (", to_string($p->{a}), ",",  to_string($p->{b}), ")\n";

    my $cid_a = circuit_for_node($p->{a});
    my $cid_b = circuit_for_node($p->{b});

    if ($cid_a < 0 && $cid_b < 0) {
        # Pair is connects to nothing : count = 2; circuit_id = next_cid
        my $circuit_id = $next_circuit_id;
        $next_circuit_id++;

        $p->{circuit_id} = $circuit_id;
        $circuit_counts->{$circuit_id} = 2;
        print " new #$circuit_id (", $circuit_counts->{$circuit_id}, ")\n";
        next;
    }

    if ($cid_a < 0 || $cid_b < 0) {
        # Pair connects to one existing circuit : count++
        my $circuit_id = $cid_a > $cid_b ? $cid_a : $cid_b;
        $p->{circuit_id} = $circuit_id;
        $circuit_counts->{$circuit_id}++;
        print " connect #$circuit_id (", $circuit_counts->{$circuit_id}, ")\n";
        $last_merge = $p;
        next;
    }

    if ($cid_a == $cid_b) {
        $p->{circuit_id} = $cid_a;
        print " noop #$cid_a\n";
        next;
    }
    
    # Pair connects to two existing circuits (merge) : count = a + b
    my $cid_to_use;
    my $cid_to_rm;
    if ($cid_a < $cid_b) {
        $cid_to_use = $cid_a;
        $cid_to_rm = $cid_b;
    }
    else {
        $cid_to_use = $cid_b;
        $cid_to_rm = $cid_a;
    }

    $p->{circuit_id} = $cid_to_use;
    $circuit_counts->{$cid_to_use} += $circuit_counts->{$cid_to_rm};
    delete $circuit_counts->{$cid_to_rm};

    $last_merge = $p;

    foreach my $other (@closest_pairs) {
        if (defined($other->{circuit_id}) && $other->{circuit_id} == $cid_to_rm) {
            $other->{circuit_id} = $cid_to_use;
        }
    }
}

my $result = $last_merge->{a}->{x} * $last_merge->{b}->{x};
print "Done ", to_string($last_merge->{a}), "<>", to_string($last_merge->{b}), " ", $result, "\n";
exit 0;

use Data::Dumper;
print Dumper($circuit_counts), "\n";
my $product = 1;
my @counts = values(%$circuit_counts);
@counts = sort { $b <=> $a } @counts;

my $i = 0;
foreach my $count (@counts) {
    print ("$count\n");

    $product *= $count;
    $i++;
    last if ($i == $multiply_count);
}

print "Product: $product\n";
