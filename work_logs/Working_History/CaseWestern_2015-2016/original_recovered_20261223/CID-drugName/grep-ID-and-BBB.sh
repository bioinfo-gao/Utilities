#find /var/www/http -type f -exec grep -iE 'STRING1|STRING2' /dev/null {} +
#find /var/www/http -type f -exec grep -i -e 'STRING' -e 'STRING2' /dev/null {} +
#find /var/www/http -type f -exec grep -i 'STRING1\|STRING2' /dev/null {} + #With some implementations, at least on GNU systems, OSX and FreeBSD, you can escape |:
#find /var/www/http -type f -exec grep -iHFf patterns.txt {} + #pattern store in a file


#cat drugbank.xml | grep  -i '<drugbank-id primary="true">' > ./drugbank-ID.txt
#cat drugbank.xml | grep  -iE '<drugbank-id primary="true">|Barrier|BBB' > ./drugbank-ID-BBB.txt
cat drugbank.xml | grep  -iE 'Barrier|BBB' > ./Barrier-ID-BBB.txt


