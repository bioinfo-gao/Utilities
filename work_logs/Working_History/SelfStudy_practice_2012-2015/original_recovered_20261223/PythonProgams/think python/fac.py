def facto(n):
    if n==0:
        return (1)
    else:
        tem=facto(n-1)
        result=n*tem
        return (result)

