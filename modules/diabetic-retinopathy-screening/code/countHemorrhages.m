function count = countHemorrhages(hemorrhageMask)

CC = bwconncomp(hemorrhageMask);

count = CC.NumObjects;

end