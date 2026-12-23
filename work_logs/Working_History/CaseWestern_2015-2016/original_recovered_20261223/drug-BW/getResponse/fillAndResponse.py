import urllib
import urllib2
url = 'http://www.drugbank.ca/'
form_data = {'query':estradiol} #, 'field2': 'drugs'}
params = urllib.urlencode(form_data)
response = urllib2.urlopen(url, params)
html = response.read()

print(html)
