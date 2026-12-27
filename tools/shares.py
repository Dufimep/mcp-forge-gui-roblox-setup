import re
t=open('/home/user/guardian-rising/src/ReplicatedStorage/Shared/Techniques.luau').read()
print(len(re.findall(r'factor = ',t)),'techniques with a factor')
