#!/usr/bin/perl -anl

use strict; use warnings;

my %ops = (
	"app" => sub { my $x = $_[0]; return sub { my ($s) = @_; $s eq "0" ? $x : $s . $x } },
	"mul" => sub { my $x = $_[0]; return sub { $_[0] * $x } },
	"div" => sub { my $x = $_[0]; return sub { int($_[0] / $x) } },
	"rep" => sub { my ($x,$y) = @_; return sub { my ($s) = @_; $s =~ s/$x/$y/g; return $s } },
	"oct" => sub { return sub { sprintf("%o", $_[0]) } },
	"bks" => sub { return sub { my ($s) = @_; $s = substr($s, 0, length($s)-1); $s eq "" ? "0" : $s } }
);

my @methods = ();

for (@F) {
	s/\[|\]//g;
	print "Field $_";
	if (/^([0-9]+)$/) {
		# print "app $1";
		push @methods, $ops{"app"}($1);
	} elsif (/^\*([0-9]+)$/) {
		# print "mul $1";
		push @methods, $ops{"mul"}($1);
	} elsif (/^\/([0-9]+)$/) {
		# print "div $1";
		push @methods, $ops{"div"}($1);
	} elsif (/^([0-9]+)->([0-9]+)$/) {
		# print "rep $1 $2";
		push @methods, $ops{"rep"}($1, $2);
	} elsif (/^oct$/) {
		# print "oct $1";
		push @methods, $ops{"oct"}();
	} elsif (/^bksp$/) {
		# print "bks $1";
		push @methods, $ops{"bks"}();
	} else {
		die "Invalid field $_";
	}
}
# print "All ops: ", join(", ", @methods);

my %reach = ();
for my $fst (@methods) {
	# print "Fst is $fst";
	for my $snd (@methods) {
		for my $trd (@methods) {
			my $res = "0";
			# print "After fst: ",
			$res = &$fst($res);
			# print "After snd ",
			$res = &$snd($res);
			print "After trd ", $res = &$trd($res);
			$reach{$res} = 1;
		}
	}
}

my $sum = 0;
for my $res (sort keys %reach) {
	$sum += $res;
	print "Reachable: $res";
}
print "Sum: $sum";

%reach = ();
my @front = ( "0" );

while (@front) {
	my $curr = pop @front;
	next if (length($curr) > 4);
	next if ($reach{$curr});
	$reach{$curr} = 1;
	print "Reached $curr for the 1st time";
	for my $m (@methods) {
		push @front, &$m($curr);
	}
}

$sum = 0;
for my $res (sort keys %reach) {
	$sum += $res;
	print "Reachable: $res";
}
print "Sum: $sum";
