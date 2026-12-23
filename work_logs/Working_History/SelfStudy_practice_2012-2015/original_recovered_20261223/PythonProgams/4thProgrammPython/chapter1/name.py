bob = ['Bob Smith', 42, 30000, 'software'] 
sue = ['Sue Jones', 45, 40000, 'hardware']
bob_last=bob[0].split()[-1]
print(bob_last)
people = [bob, sue]                                 # reference in list of lists 
for person in people: 
     print(person)
sue[2] *= 1.25
print(sue[2],people[1][0])
