# Tests for the Jewish Passover, Delta T and the Milankovich (astronomical) Pascha.

use strict;
use warnings;

use Test::More;
use Ponomar::JDate;
use Ponomar::Util qw(getPassover getDeltaT getMilankovichPascha);

## getPassover: 15 Nisan, as a date on the Julian calendar.
## Expected values come from an independent implementation of the Hebrew
## calendar (Reingold & Dershowitz, Calendrical Calculations). Years 18, 1592,
## 1603 and 1614 used to be wrong because a negative Q was truncated with int().
my @passover = (
	# year, Julian month, Julian day   # Gregorian date
	[   18, 3, 20 ],
	[ 1592, 3, 18 ],                    # 28 March 1592
	[ 1603, 3, 17 ],                    # 27 March 1603
	[ 1614, 3, 15 ],                    # 25 March 1614
	[ 1700, 3, 24 ],                    #  4 April 1700
	[ 1900, 4,  1 ],                    # 14 April 1900
	[ 2023, 3, 24 ],                    #  6 April 2023
	[ 2024, 4, 10 ],                    # 23 April 2024
	[ 2025, 3, 31 ],                    # 13 April 2025
	[ 2026, 3, 20 ],                    #  2 April 2026
	[ 2027, 4,  9 ],                    # 22 April 2027
	[ 2037, 3, 18 ],                    # 31 March 2037
	[ 2040, 3, 16 ],                    # 29 March 2040
);

foreach my $t (@passover) {
	my ($year, $month, $day) = @$t;
	my $p = getPassover($year);
	is(sprintf('%d-%02d-%02d', $p->getYear(), $p->getMonth(), $p->getDay()),
	   sprintf('%d-%02d-%02d', $year, $month, $day),
	   "Passover $year");
}

## getDeltaT: after 2150 the Espenak-Meeus formula is -20 + 32 u^2, u = (y - 1820) / 100.
sub deltaT { return getDeltaT(Ponomar::JDate->new(@_)) }

cmp_ok(abs(deltaT(3, 1, 2500) - 1460.6), '<', 1, 'Delta T in 2500 is about 1460 s');
cmp_ok(abs(deltaT(3, 1, 3000) - 4437.3), '<', 1, 'Delta T in 3000 is about 4437 s');
cmp_ok(abs(deltaT(12, 1, 2150) - deltaT(1, 1, 2151)), '<', 5, 'Delta T is continuous across 2150/2151');
cmp_ok(abs(deltaT(3, 1, 2026) - 75), '<', 5, 'Delta T in 2026 is about 75 s');

## getMilankovichPascha: returns a Sunday; dates given on the Gregorian calendar.
foreach my $t ([2026, 4, 5], [2468, 4, 8]) {
	my ($year, $month, $day) = @$t;
	my $p = getMilankovichPascha($year);
	is(sprintf('%d-%02d-%02d', $p->getYearGregorian(), $p->getMonthGregorian(), int($p->getDayGregorian())),
	   sprintf('%d-%02d-%02d', $year, $month, $day),
	   "Milankovich Pascha $year");
	is($p->getDayOfWeek(), 0, "Milankovich Pascha $year is a Sunday");
}

done_testing();
