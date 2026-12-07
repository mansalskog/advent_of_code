#!/usr/bin/perl -nl

my $colors="roybgv";

sub candidates {
	if ($_[0] eq "") {
		return "";
	}
	my $fst = substr($_[0], 0, 1);
	my $rst = substr($_[0], 1);
	my @cands = candidates($rst);
	if ($fst eq "?") {
		my @r = map { "r" . $_ } @cands;
		my @o = map { "o" . $_ } @cands;
		my @y = map { "y" . $_ } @cands;
		my @b = map { "b" . $_ } @cands;
		my @g = map { "g" . $_ } @cands;
		my @v = map { "v" . $_ } @cands;
    return ( @cands, @r, @o, @y, @b, @g, @v );
	} else {
		return map { $fst . $_ } @cands;
	}
}

sub try {
  my ($len, $target) = @_;
	my @cands = candidates(substr($target, 0, $len));
	# print "candiadtes @cands";
	my $idx = 0;
	for my $c (@cands) {
		# print "trying $idx /  $#cands";
		$idx++;
		my $res = substr($c x length($target), 0, length($target));
		my $match = $target;
	 	$match =~ s/\?/\./g;
		# print "trying $c got $res against $match";
		if ($res =~ m/^$match$/) {
      return $c;
		}
	}

	return undef;
}

print "current $_";
for (my $i=1; $i<=length($_); $i++) {
	# print "trying length $i / ", length($_);
	if (my $pat = try($i, $_)) {
		print "found $pat";
		$total += length($pat);
		last;
	}
}

}{
print "fucking $total";
