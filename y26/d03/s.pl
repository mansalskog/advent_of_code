#!/usr/bin/perl

sub I{
	my ($a,$b)=@_;
	0<=$a && $a<=$#c && 0<=$b && $b<=$#c && "#" eq $c[$a][$b];
}

push @c, [chomp && split(//)] while(<>);

$n=0;
$part2=1;
for $y (0..$#c-1) {
	$w=$#{$c[$y]};
	for $x (0..$w-1) {
		for $dy (1..$#c-$y) {
			for $dx (0..($part2?$w-$x:0)) {
				# print "$x,$y = $c[$y][$x]\n";
				# print "$x+$s,$y = $c[$y][$x+$s]\n";
				# print "$x,$y+$s = $c[$y+$s][$x]\n";
				# print "$x+$s,$y+$s = $c[$y+$s][$x+$s]\n";

				I($y,$x) or next;
				I($y+$dy,$x+$dx) or next;
				I($y+$dx,$x-$dy) or next;
				I($y+$dy+$dx,$x+$dx-$dy) or next;
				$n++;
			}
		}
	}
}
print "$n\n";
