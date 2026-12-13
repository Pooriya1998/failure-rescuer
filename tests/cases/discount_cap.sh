# No hotel may offer more than 50 percent discount.
awk -F, 'NR > 1 && $4 > 50 { print "discount too high for " $2 ": " $4 "%"; bad = 1 } END { exit bad }' data/hotels.csv
