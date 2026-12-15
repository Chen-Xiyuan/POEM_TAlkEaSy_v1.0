# POEM-TAlkEaSy version 1.1

developed by Xiyuan Chen (xiyuanchenemail@gmail.com)

supported by Ph.D. supervisor Prof. Tim Lenton (T.M.Lenton@exeter.ac.uk)

Related paper: Chen and Lenton, TAlkEaSy: the Total Alkalinity Earth System Model v1.0 for exploring climate, redox and ocean chemistry over geologic time.

This repository contains the one-box model and input files for the GMD model description paper.

## Folders

- `POEM_core` contains the reusable POEM platform source code.
- `POEM_TAlkEaSy` contains the model equations, parameters, run scripts and forcing files.

Keep these two folders together. The setup script uses the local copy of POEMCore.

## To run

Open Julia in the folder containing this README. The supplied environment was prepared with Julia 1.13.1.

```julia

cd("POEM_TAlkEaSy")

include("scripts/setup_core_from_local_dev_once.jl")

import POEMCore

import API_TAlkEaSy

include("scripts/run_TAlkEaSy_singlerun.jl")

```


