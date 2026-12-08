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

sub remove {
	my ($c,$pt) = @_;
	if ($pt == 1 || $pt == 2 || $pt == 3) {
		print "Trying to remove $pt";
	}
	for my $k (keys %$c) {
		if ($k == $pt) {
			delete $c->{$k};
		} else {
			@{ $c->{$k} } = grep { $_ != $pt } @{ $c->{$k} };
		}
	}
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

	for (my $cnt=0; $cnt<=20; $cnt++) {
		my @ks = keys %c;
		print "We have $#ks with side ", sqrt ($#ks+1);
		my @corners = ();
		for (sort keys %c) {
			my @to = @{ $c{$_} };
			if ($#to+1 == 2) {
				# print "$_ is a corner connected to ", join(",", @to);
				push @corners, $_;
			}
			if ($_ == 1 || $_ == 2 || $_ == 3 || $_ == 2026) {
				# print "$_ is connected to ", join(",", @to);
			}
		}

		my @walls = ();
		for (my $i=0; $i<=3; $i++) {
			for (my $j=$i+1; $j<=3; $j++) {
				# print "Testing corner $i $j ", $#ks+1, "\n";
				my $c1 = $corners[$i];
				my $c2 = $corners[$j];
				my @path = search(\%c, $c1, $c2);
				if ($#path+1 == sqrt($#ks+1) ) {
					# print "Path from $c1 to $c2 is ", join(" ", @path), " with length $#path";
					for my $w (@path) {
						my @to = @{ $c{$w} };
						if ($#to+1 == 2) {
							# print "$w is a corner";
							push @walls, $w;
						} elsif ($#to+1 == 3) {
							# print "$w is a wall";
							push @walls, $w;
						}
					}
				}
			}
		}

		print "Removing $#walls wall points\n";
		for my $w (@walls) {
			remove(\%c, $w);
		}
		my @ks1 = keys %c;
		print "We now have this many points: ", $#ks1;
	}

	if (0) {
		my @path = search(\%c, 1, 2);
		print "Path from 1 to 2 is ", join(" ", @path), " with length $#path";
		@path = search(\%c, 2, 3);
		print "Path from 2 to 3 is ", join(" ", @path), " with length $#path";
		@path = search(\%c, 3, 1);
		print "Path from 3 to 1 is ", join(" ", @path), " with length $#path";
	}
}
