@grep emitted %1 | gawk "{ print $3, $6, substr($10,2) }" | gawk "{ ti+=$1; tb+=$2; ts+=$3; } END { print ti, tb, ts; }"
