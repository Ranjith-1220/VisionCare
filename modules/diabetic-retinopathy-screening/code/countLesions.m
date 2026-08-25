function count = countLesions(mask)

components = bwconncomp(mask);

count = components.NumObjects;

end