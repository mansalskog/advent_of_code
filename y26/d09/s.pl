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
