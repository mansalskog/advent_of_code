#!/usr/bin/perl
use strict; use warnings;

sub e_cond {
	my ($d, $cmp, $e, $acc) = @_;
	if (!$cmp) {
		print "Evaluating: if true\n";
		return 1;
	}
	print "Evaluating: if $d $cmp $e\n";
	$d = $acc if $d eq "acc";
	$e = $acc if $e eq "acc";
	return $d > $e if ($cmp eq ">");
	return $d < $e if ($cmp eq "<");
}

sub e_expr {
	my ($b, $op, $c, $acc) = @_;
	print "Evaluating: acc = $b $op $c\n";
	$b = $acc if $b eq "acc";
	$c = $acc if $c eq "acc";
	my $mul = $op eq "-" ? -1 : 1;
	return $b + $mul * $c;
}

# Parses a statement and evaluates it 
sub p_stmt {
	my ($s, $acc) = @_;
	my $term = "[a-z]+";
	my $num = "[+-]?[0-9]+";
	my ($a, $b, $op, $c, $d, $cmp, $e) = ($s =~ m/($term) = ($term|$num) ([+-]) ($term|$num)(?:$| if ($term) ([<>]) ($num))/);
	print "Before: acc = $acc\n";
	if (e_cond($d, $cmp, $e, $acc)) {
		$acc = e_expr($b, $op, $c, $acc);
	}
	print "Now: acc = $acc\n";
	return $acc;

}

my $acc = 2026;
while (<>) {
	chomp;
	$acc = p_stmt $_, $acc;
}
