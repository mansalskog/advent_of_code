#!/usr/bin/perl -l 

use strict; use warnings;

my %direct = ();
my %position = ();

sub fnd {
	my ($w) = @_;
	if ($position{$w}) {
		return @{ $position{$w} };
	}
	if (!$direct{$w}) {
		print "CANT FIND $w, trying next";
		return undef;
	}
  my @d = @{ $direct{$w} };
	my $x;
	my $y;
	print "$w is ", join(" AND ", @d);
	for my $d (@d) {
		if ($d =~ m/at ([0-9]+),([0-9]+)/) {
			$x = $1;
			$y = $2;
		} elsif ($d =~ m/([+-][0-9]+),([+-][0-9]+) from ([A-Z]+)/) {
			my ($dx,$dy,$alp) = ($1,$2,$3);
			my @alp_p = fnd($alp);
			next unless @alp_p;
			my ($x1,$y1) = @alp_p;
			$x = $x1 + $dx;
			$y = $y1 + $dy;
			print "Moving $1,$2 from $x1,$y1 to arrive at $x,$y";
		} elsif ($d =~ m/between ([A-Z]+) and ([A-Z]+)/) {
			my ($alp,$bet) = ($1,$2);
			my @alp_p = fnd($alp);
			next unless @alp_p;
			my ($x1,$y1) = @alp_p;
			my @bet_p = fnd($bet);
			next unless @bet_p;
			my ($x2,$y2) = @bet_p;
			$x = ($x2 - $x1) / 2 + $x1;
			$y = ($y2 - $y1) / 2 + $y1;
			print "Finding middle of $alp $x1,$y1 and $bet $x2,$y2 to be $x,$y";
			if ($x != int($x) || $y != int($y)) {
				die "Something broke";
			}
		} else {
			die "Invalid route: [$d] for ", $w;	
		}
	}
	print "Found ", $w, " at $x,$y";
	@position{$w} = [$x,$y];
	return @{ $position{$w} };
}

while (<>) {
	chomp;
	my @p = split / is /;
	push @{ $direct{$p[0]} }, $p[1];
}

my ($x,$y) = fnd("SHOVEL");
print "$x,$y";

($x,$y) = fnd("X");
print "$x,$y";
