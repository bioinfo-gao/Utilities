import MySQLdb 
db = MySQLdb.connect(host="localhost", user="root",passwd="REDACTED", db="PythonU") 
cursor = db.cursor() 
recs = cursor.execute("SELECT * FROM Students") 
for x in range(recs):
    print(cursor.fetchone()) 
