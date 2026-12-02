#!/usr/bin/perl

sub move {
	my ($to, $pos) = @_;
	my $order="roygbvroygbv";
	my $nxt=index $order, $to, ($pos + 1) % 6;
	my $delta=($nxt-$pos+6)%6;
	$delta==0 and $delta=6;
	$delta
}

$pos=0;
$prog=<>;
$sum=0;
while ($prog =~ /(.)/g) {
	$delta=move $1, $sum;
	print $delta,"\n";
	$sum += $delta;
}
print $sum, "\n";


# Part 2
while ($prog =~ /(.)/g) {
	$cnt{$1}++;
}

# while we have any chars left to use
$pos = 0;
$prog2 = "";
while (%cnt) {
	$bestdel=0;
	$bestchar=undef;
	for $c (keys %cnt) {
		my $delta = move $c, $pos;
		if ($delta > $bestdel) {
			$bestdel = $delta;
			$bestchar=$c;
		}
	}
	print "using ", $bestchar, "with ", $cnt{$bestchar}, "\n";
	$pos += $bestdel;
	$prog2 .= $bestchar;
	if (--$cnt{$bestchar} <= 0) {
		delete $cnt{$bestchar};
	}
}
print $prog2, "\n";
print $pos;
