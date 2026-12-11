#!/bin/bash

#list environments
conda env list

#show the packages in root environment
conda list

#show the packages in aligners environment
conda list -n aligners

# Use star
source activate aligners
star
source deactivate

#install bzip2 to certain environment
conda install -n bds_atac_py3 bzip2
