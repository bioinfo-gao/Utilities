def average(*numbers):
    if len(numbers)==0:
        return none
    else:
        total = sum(numbers)
        return float(total)/len(numbers)
