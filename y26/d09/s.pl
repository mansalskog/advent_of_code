#!/usr/bin/perl

use strict; use warnings;

sub tile {
	my ($board, $x, $y) = @_;
	return "#" if ($y < 0 || $y > $#$board);
	my $row = $board->[$y];
	return "#" if ($x < 0 || $x > $#$row);
	return $row->[$x];
}

sub up {
	my ($board, $x, $y) = @_;
	my $t = tile($board, $x, $y-1);
	return "B" if ($t =~ m/[#JL-]/); # blocked
	return "C" if ($t =~ m/[F|7]/); # connecting
	return "N"; # none
}

sub down {
	my ($board, $x, $y) = @_;
	my $t = tile($board, $x, $y+1);
	return "B" if ($t =~ m/[#7F-]/);
	return "C" if ($t =~ m/[J|L]/);
	return "N";
}

sub left {
	my ($board, $x, $y) = @_;
	my $t = tile($board, $x-1, $y);
	return "B" if ($t =~ m/[#7J|]/);
	return "C" if ($t =~ m/[-FL]/);
	return "N";
}

sub right {
	my ($board, $x, $y) = @_;
	my $t = tile($board, $x+1, $y);
	return "B" if ($t =~ m/[#FL|]/);
	return "C" if ($t =~ m/[-J7]/);
	return "N";
}

# Find all points that can be deduced immediately from the current board, and
# repair them
sub repair {
	my ($board) = @_;
	my $n = 0;
	for (my $y=0; $y <= $#$board; $y++) {
		my $row = $board->[$y];
		for (my $x=0; $x <= $#$row; $x++) {
			next if ($row->[$x] ne ".");
			my @a=($board,$x,$y);
			my $c;
			if (left(@a) eq "B" && up(@a) eq "B") {
				$c = "F";
			} elsif (right(@a) eq "C" && down(@a) eq "C") {
				$c = "F";
			} elsif (left(@a) eq "B" && down(@a) eq "B") {
				$c = "L";
			} elsif (right(@a) eq "C" && up(@a) eq "C") {
				$c = "L";
			} elsif (right(@a) eq "B" && up(@a) eq "B") {
				$c = "7";
			} elsif (left(@a) eq "C" && down(@a) eq "C") {
				$c = "7";
			} elsif (right(@a) eq "B" && down(@a) eq "B") {
				$c = "J";
			} elsif (left(@a) eq "C" && up(@a) eq "C") {
				$c = "J";
			} elsif (left(@a) eq "C" && right(@a) eq "C") {
				$c = "-";
			} elsif (up(@a) eq "B" && down(@a) eq "B") {
				$c = "-";
			} elsif (up(@a) eq "C" && down(@a) eq "C") {
				$c = "|";
			} elsif (left(@a) eq "B" && right(@a) eq "B") {
				$c = "|";
			}
			if ($c) {
				$row->[$x] = $c;
				$n++;
			}
		}
	}
	return $n;
}

# An integer key for the node, for simplicity
sub nodekey {
	my ($board,$x,$y) = @_;
	my $k = ($#$board+1) * $x + $y;
	# print "Assigning node $x, $y the key $k\n";
	return $k;
}

# Construct a graph of all connections
sub constr_graph {
	my ($board) = @_;
	my %g = ();
	# Construct from the board
	for (my $y=0; $y <= $#$board; $y++) {
		my $row = $board->[$y];
		for (my $x=0; $x <= $#$row; $x++) {
			my $c = $row->[$x];
			my %n = ();
			if ($c eq "#") {
				$g{$x,$y} = [];
			} elsif ($c eq ".") {
				# "Open" nodes can be connected to any, the problem is about removing
				# connections until they have only two
				$n{$x-1,$y} = 1;
				$n{$x+1,$y} = 1;
				$n{$x,$y-1} = 1;
				$n{$x,$y+1} = 1;
			} elsif ($c eq "-") {
				$n{$x-1,$y} = 1;
				$n{$x+1,$y} = 1;
			} elsif ($c eq "|") {
				$n{$x,$y-1} = 1;
				$n{$x,$y+1} = 1;
			} elsif ($c eq "F") {
				$n{$x+1,$y} = 1;
				$n{$x,$y+1} = 1;
			} elsif ($c eq "7") {
				$n{$x-1,$y} = 1;
				$n{$x,$y+1} = 1;
			} elsif ($c eq "L") {
				$n{$x+1,$y} = 1;
				$n{$x,$y-1} = 1;
			} elsif ($c eq "J") {
				$n{$x-1,$y} = 1;
				$n{$x,$y-1} = 1;
			}
			$g{$x,$y} = \%n;
		}
	}
	return \%g;
}

sub reduce_graph {
	my ($g) = @_;
	# Derive limits on connections from the neighbors
	# This also removes any connections to "out of bounds"
	my $del = 0;
	for my $node (keys %{$g}) {
		my ($x, $y) = split /$;/, $node;
		my %n = %{$g->{$x,$y}};
		for my $other (keys %n) {
			my ($ox, $oy) = split /$;/, $other;
			if (!exists $g->{$ox,$oy}) {
				# print "$x,$y is connected to $ox,$oy which does not exist\n";
				delete $g->{$x,$y}->{$ox,$oy};
				$del++;
			} elsif (!$g->{$ox,$oy}->{$x,$y}) {
				# print "$x,$y is connected to $ox,$oy, but not the reverse\n";
				delete $g->{$x,$y}->{$ox,$oy};
				$del++;
			}
		}
	}
	return $del;
}

# Create a graph representation that's stored by undirected edges, and each edge
# can be "fixed" or "undecided".
sub edge_graph {
	my ($g,$board) = @_;
	my %G = ();
	# All connections known for certain are represented by 1
	for my $node (keys %{$g}) {
		my ($x, $y) = split /$;/, $node;
		my %n = %{$g->{$x,$y}};
		if (scalar(keys %n) == 2) {
			for my $other (keys %n) {
				my ($ox,$oy) = split /$;/, $other;
				# make sure to always store the edges in order, because they are undirected
				my ($k1,$k2) = sort {$a<=>$b} (nodekey($board,$x,$y), nodekey($board,$ox,$oy));
				$G{$k1,$k2} = 1;
			}
		}
	}
	# All "speculative" connections are representety by 1
	for my $node (keys %{$g}) {
		my ($x, $y) = split /$;/, $node;
		my %n = %{$g->{$x,$y}};
		if (scalar(keys %n) > 2) {
			for my $other (keys %n) {
				my ($ox,$oy) = split /$;/, $other;
				# make sure to always store the edges in order, because they are undirected
				my ($k1,$k2) = sort {$a<=>$b} (nodekey($board,$x,$y), nodekey($board,$ox,$oy));
				if ($G{$k1,$k2}) {
					# print "The connection between $x,$y ($k1) and $ox,$oy ($k2) is already known!\n";
				} else {
					$G{$k1,$k2} = 2;
				}
			}
		}
	}
	my $known = 0;
	my $undec = 0;
	for my $edge (keys %G) {
		$known++ if ($G{$edge} == 1);
		$undec++ if ($G{$edge} == 2);
	}
	print "We have $undec undecided edges and $known known edges, total ", scalar(keys %G), "\n";
	return %G;
}

sub verify_graph {
	my ($G,$print) = @_;
	my %G = %{$G};
	my %visited = (); # Contains the node indices to be visited
	for my $edge (keys %G) {
		my ($k1,$k2) = split /$;/, $edge;
		$visited{$k1}++;
		$visited{$k2}++;
	}
	for my $k (keys %visited) {
		if ($visited{$k} > 2) {
			$print and print "Node $k has too many edges!\n";
			return 0;
		}
	}
	my $start = (sort keys %visited)[0];
	my $node = $start;
	do {
		my $next = -1;
		for my $cand (keys %visited) {
			next if $visited{$cand};
			if ($G{$node,$cand}) {
				$next = $cand;
				last;
			}
		}
		if ($next == -1) {
			$print and print "No more possible nodes to visit from $node!\n";
			return 0;
		}
		# print "Moving from node $node to $next\n";
		$visited{$node} = 1;
		$node = $next;
	} while ($node != $start);
	print "Came back to the start";
	return 1;
}

# Find all uncecided edges and check all possible values for them. This will
# take 2^N tries where N is the number of undecided edges. Each try involves
# checking the whole graph using verify_graph which checks that each node
# has exactly two edges, and that the entire graph is one full loop.
sub brute_force {
	my ($G) = @_;
	my %G = %{$G};
	# List of strings which are undecided edges
	my @undec = ();
	for my $edge (keys %G) {
		if ($G{$edge} == 2) {
			push @undec, $edge;
		}
	}
	my $N = $#undec+1;
	print "We have $N undecided edges\n";
	for (my $i=0; $i< 1<<$N; $i++) {
		my $r = int(rand(1<<$N));
		my $print = 1; # ($i % 100000 == 0);
		$print and printf "Trying configuration: %0*b which is %.3f%%\n", $N, $r, ($i / (1<<$N) * 100);
		for (my $j = 0; $j <= $#undec; $j++) {
			my $edge = $undec[$j];
			my $v = ($r >> $j) & 1;
			# print "setting edge $edge to $v\n";
			$G{$edge} = $v;
		}
		my $valid = verify_graph(\%G,$print);
		last if ($valid);
	}
}

our %times = (
	"|" => 2,
	"-" => 3,
	"F" => 5,
	"7" => 7,
	"L" => 11,
	"J" => 13);

sub score {
	my ($board) = @_;
	my $score = 0;
	for (my $y=0; $y <= $#$board; $y++) {
		my $row = $board->[$y];
		for (my $x=0; $x <= $#$row; $x++) {
			my $t = $times{$row->[$x]};
			if ($t) {
				$score += $t * (1 + $y + 1000 * $x);
			}
		}
	}
	return $score;
}

sub print_board {
	my ($board) = @_;
	for my $row (@{ $board }) {
		print join("", @{ $row }), "\n";
	}
	print "\n";
}

my @board=();
$board[$#board+1] = do {chomp; [split(//)]} while(<>);

do {
	print_board(\@board);
} while (repair(\@board));
print "Score: ", score(\@board), "\n";

my $g = constr_graph(\@board);
print "Removed ", reduce_graph($g), " connections from the graph\n";
print "Removed ", reduce_graph($g), " connections from the graph\n";
print "Removed ", reduce_graph($g), " connections from the graph\n";
my %G = edge_graph($g, \@board);
verify_graph(\%G);
brute_force(\%G);
