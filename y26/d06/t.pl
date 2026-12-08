#!/usr/bin/perl -nlF-

use strict; use warnings;

sub search {
	my ($c,$from,$to) = @_;
	my @front = ($from);
	my %prev = ($from => 0); # 0 is sentinel for start
	while (@front) {
		my $curr = shift @front;
		last if $curr == $to;
		my @neighbors = @{ $c->{$curr} };
		for my $nxt (@neighbors) {
			next if exists $prev{$nxt};
			$prev{$nxt} = $curr;
			push @front, $nxt;
		}
	}
	my $curr = $to;
	my @path = ();
	while ($curr != 0) {
		push @path, $curr;
		$curr = $prev{$curr};
	}
	return reverse(@path);
}

our %c;
BEGIN {%c = ();}

# print "mapping from ", $F[0];
for (split(/,/, $F[1])) {
	# print "mapping to $_";
	push @{ $c{$_} }, $F[0];
	push @{ $c{$F[0]} }, $_;
}

END {
	my %pos = ();
	$pos{1} = [47,30];
	$pos{2} = [29,59];
	$pos{3} = [56,35];
	my @ks = keys %c;
	print "We have $#ks with side ", sqrt ($#ks+1);
	my @corners = ();
	for (sort keys %c) {
		my @to = @{ $c{$_} };
		if ($#to+1 == 2) {
			print "$_ is a corner connected to ", join(",", @to);
			push @corners, $_;
		}
		if ($_ == 1 || $_ == 2 || $_ == 3 || $_ == 2026) {
			print "$_ is connected to ", join(",", @to);
		}
	}
	for (my $i=0; $i<=3; $i++) {
		my $c1 = $corners[$i];
		my $c2 = $corners[($i+1)%3];
		my @path = search(\%c, $c1, $c2);
		print "Path from $c1 to $c2 is ", join(" ", @path), " with length $#path";
	}

	my @path = search(\%c, 1, 2);
	print "Path from 1 to 2 is ", join(" ", @path), " with length $#path";
	@path = search(\%c, 2, 3);
	print "Path from 2 to 3 is ", join(" ", @path), " with length $#path";
	@path = search(\%c, 3, 1);
	print "Path from 3 to 1 is ", join(" ", @path), " with length $#path";
}
