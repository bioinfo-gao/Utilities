import string

def process_file(filename):
    hist_count = dict()
    fp = open(filename)
    for line in fp:
        process_line(line, hist_count)
    return hist_count

def process_line(line, hist_count):
    line = line.replace('-', ' ')

    for word in line.split():
        word = word.strip(string.punctuation + string.whitespace)
        word = word.lower()
        hist_count[word]=hist_count.get(word,0)+1

hist=process_file("emma.txt")

def total_words(hist):
    return sum(hist.values())

def different_words(hist):
    return len(hist)

print("total words is ", total_words(hist))
print("total diferent words is ", different_words(hist))

def most_common(hist):
    """Makes a list of the key-value pairs from a histogram and
    sorts them in descending order by frequency."""
    t = []
    for key, value in hist.items():
        t.append((value, key))

    t.sort()
    t.reverse()
    return t


def print_most_common(hist, num=10):
    """Prints the most commons words in a histgram and their frequencies.
        hist: histogram (map from word to frequency
    num: number of words to print
    """
    t = most_common(hist)
    print ('The most common words are:')
    for freq, word in t[:num]:
        print (word, '\t', freq)

print_most_common(hist, num=10)

