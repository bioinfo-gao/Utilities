#!/bin/sh

# example invocation: time qsub -t 100-111:3 -cwd ./test.sh

if [ "x$SGE_TASK_ID" = "x" ]; then
    echo "Must be run as an array job (ie. with -t)." 1>&2
    exit 1
fi

echo first $SGE_TASK_FIRST last $SGE_TASK_LAST step $SGE_TASK_STEPSIZE start $SGE_TASK_ID

start=$SGE_TASK_ID
let end="$start + $SGE_TASK_STEPSIZE - 1"

# this shouldn't happen
if [ $end -lt $start ]; then echo "end $end less than start $start" 1>&2; exit 2; fi

for (( h=$start; h<=$end; h++)); do
  echo $h
done

exit $end
