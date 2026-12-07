#!/usr/bin/perl -l 

use strict; use warnings;

sub reduce {
	my @eqs = @_;
	my @red = ();
	my %removed = ();
	OUTER: for (my $i=0; $i<=$#eqs; $i++) {
		next if $removed{$i};
		for (my $j=$i+1; $j<=$#eqs; $j++) {
			if (my ($ia, $ib, $ic) = $eqs[$i] =~ m/([A-Z]+) is between ([A-Z]+) and ([A-Z]+)/) {
				if (my ($ja, $jb, $jc) = $eqs[$j] =~ m/([A-Z]+) is between ([A-Z]+) and ([A-Z]+)/) {
					if (($ib eq $jb && $ic eq $jc) || ($ib eq $jc && $ic eq $jb)) {
						my $r = "$ia is +0,+0 from $ja";
						print "Reducing $eqs[$i] and $eqs[$j] to $ia = $ja i.e. $r";
						$removed{$i} = 1; # Not needed, but still
						$removed{$j} = 1;
						push @red, "$r";
						next OUTER;
					}
				}
			}


			if (my ($ia,$idx,$idy,$ib) = $eqs[$i] =~ m/([A-Z]+) is ([+-]?[0-9]+),([+-]?[0-9]+) from ([A-Z]+)/) {
				if (my ($ja,$jdx,$jdy,$jb) = $eqs[$j] =~ m/([A-Z]+) is ([+-]?[0-9]+),([+-]?[0-9]+) from ([A-Z]+)/) {
					if ($ib eq $ja) {
						my $dx = $idx+$jdx;
						my $dy = $idy+$jdy;
						my $r = "$ia is $dx,$dy from $jb";
						print "Reducing $eqs[$i] and $eqs[$j] to $r";
						$removed{$i} = 1; # Not needed, but still
						$removed{$j} = 1;
						push @red, "$r";
						next OUTER;
					} elsif ($ia eq $jb) {
						my $dx = $idx+$jdx;
						my $dy = $idy+$jdy;
						my $r = "$ja is $dx,$dy from $ib";
						print "Reducing $eqs[$i] and $eqs[$j] to $r";
						$removed{$i} = 1; # Not needed, but still
						$removed{$j} = 1;
						push @red, "$r";
						next OUTER;
					} elsif ($ia eq $ja) {
						my $dx = -$idx+$jdx;
						my $dy = -$idy+$jdy;
						my $r = "$ib is $dx,$dy from $jb";
						print "Reducing $eqs[$i] and $eqs[$j] to $r";
						$removed{$i} = 1; # Not needed, but still
						$removed{$j} = 1;
						push @red, "$r";
						next OUTER;
					} elsif ($ib eq $jb) {
						my $dx = $idx-$jdx;
						my $dy = $idy-$jdy;
						my $r = "$ia is $dx,$dy from $ja";
						print "Reducing $eqs[$i] and $eqs[$j] to $r";
						$removed{$i} = 1; # Not needed, but still
						$removed{$j} = 1;
						push @red, "$r";
						next OUTER;
					}
				}
			}
		}
		# Not reducible now
		push @red, $eqs[$i];
	}
	print "Reduced $#eqs+1 equations into $#red+1";
	return @red;
}

our %vals = ();

sub solve {
	my ($e) = @_;
	if (my ($a,$x,$y) = $e =~ m/([A-Z]+) is at ([0-9]+),([0-9]+)/) {
		$vals{$a} = [$x,$y];
	} elsif (my ($a,$dx,$dy,$b) = $e =~ m/([A-Z]+) is ([+-]?[0-9]+),([+-]?[0-9]+) from ([A-Z]+)/) {
		if ($vals{$b}) {
			print "Solving for $a from $b";
			my ($xb,$yb) = @{$vals{$b}};
			print "Overwriting $a" if $vals{$a};
			$vals{$a} = [$xb+$dx,$yb+$dy];
		} elsif ($vals{$a}) {
			print "Solving for $b from $a";
			my ($xa,$ya) = @{$vals{$a}};
			print "Overwriting $b" if $vals{$b};
			$vals{$b} = [$xa-$dx,$ya-$dy];
		} else {
			# print "Can't solve $e now";
			return 0;
		}
	} elsif (my ($a, $b, $c) = $e =~ m/([A-Z]+) is between ([A-Z]+) and ([A-Z]+)/) {
		if ($vals{$b} && $vals{$c}) {
			print "Solving for $a from $b and $c";
			my ($xb,$yb) = @{$vals{$b}};
			my ($xc,$yc) = @{$vals{$c}};
			my $xa = ($xb + $xc) / 2;
			my $ya = ($yb + $yc) / 2;
			print "Overwriting $a" if $vals{$a};
			$vals{$a} = [$xa,$ya];
		} elsif ($vals{$a} && $vals{$c}) {
			print "Solving for $b from $a and $c";
			my ($xa,$ya) = @{$vals{$a}};
			my ($xc,$yc) = @{$vals{$c}};
			my $xb = $xc - 2*$xa;
			my $yb = $yc - 2*$xa;
			print "Overwriting $b" if $vals{$b};
			$vals{$b} = [$xb,$yb];
		} elsif ($vals{$a} && $vals{$b}) {
			print "Solving for $c from $a and $b";
			my ($xa,$ya) = @{$vals{$a}};
			my ($xb,$yb) = @{$vals{$b}};
			my $xc = $xb - 2*$xa;
			my $yc = $yb - 2*$ya;
			print "Overwriting $c" if $vals{$c};
			$vals{$c} = [$xc,$yc];
		} else {
			# print "Can't solve $e now";
			return 0;
		}
	} else {
		die "Invalid equation $e";
	}
	return 1;
}

my @eqn = <>;
my @next = @eqn;
my $tries = 0;
while (@next && $tries++ < 100) {
	my @curr = @next;
	@next = ();
	while (@curr) {
		my $e = shift @curr;
		chomp $e;
		# print "Solving $e";
		if (solve($e)) {
			print "Solved it";
		} else {
			# print "Failed";
			push @next, $e;
		}
	}
	print "Still have $#next unsolved, retrying";
	@next = reduce(@next);
}

for (@next) {
	print "Unsolved: $_";
}

print join ",", @{$vals{"SHOVEL"}};
print join ",", @{$vals{"H"} // []};
