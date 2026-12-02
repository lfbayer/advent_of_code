#!/usr/bin/perl

use strict;
use warnings;

use Data::Dumper;

my $numbers = {};
while (<>) {
    chomp;

    my $value = $numbers->{$_} || {
        value => $_,
        count => 0
    };
    $numbers->{$_} = $value;

    $value->{count}++
}


sub multiply_first_three
{
    my ($one, $two, $three) = @_;

    my $product = $one * $two * $three;

    print "Product: ", $product, "\n";
}

my @sorted = sort { $b->{count} <=> $a->{count} } values(%$numbers);
my @values = map { $_->{value} } @sorted;

multiply_first_three(@values);
multiply_first_three(reverse(@values));
