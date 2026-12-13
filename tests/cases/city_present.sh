# Every hotel needs a city, otherwise search by city cannot find it.
awk -F, 'NR > 1 && $3 == "" { print "missing city for " $2; bad = 1 } END { exit bad }' data/hotels.csv
