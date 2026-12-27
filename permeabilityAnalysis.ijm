/*
 * Authors: RLP, CFLC
 */

// first file
t1Path = File.openDialog("Select a file (.tif) for the first stack");
open(t1Path);
t1FileName = File.getName(t1Path);
t1Stem = File.getNameWithoutExtension(t1FileName);
t1InputID = getImageID();

// second file
t2Path = File.openDialog("Select a file (.tif) for the second stack");
open(t2Path);
t2FileName = File.getName(t2Path);
t2Stem = File.getNameWithoutExtension(t2FileName);
t2InputID = getImageID();

// provide classifier
classifierPath = File.openDialog("Select the classifier");

// retrieving output directory
outputDir = File.getDirectory(t1Path);

// standardize binary image settings
setOption("BlackBackground", true);

// wait for user interaction
waitForUser("Waiting for user input", "Please align samples if necessary and select the subset of z-stacks to be considered");

// first file, process image and segment
selectImage(t1InputID);
run("Duplicate...", "duplicate");
t1WorkingID = getImageID();
run("Subtract Background...", "rolling=50 stack");
run("Enhance Contrast...", "saturated=0.35 use");
run("Trainable Weka Segmentation 3D");
wait(2000);
call("trainableSegmentation.Weka_Segmentation.loadClassifier", classifierPath);
wait(1000);
call("trainableSegmentation.Weka_Segmentation.getResult");
waitForUser("Check segmentation", "Please check classification before proceeding.");

// geometric computation
run("Clear Results");
selectWindow("Classified image");
t1ClassifiedID = getImageID();
run("8-bit");
run("3D Manager");
Ext.Manager3D_AddImage();
wait(1000)
Ext.Manager3D_SelectAll();
wait(1000)
Ext.Manager3D_Measure();
wait(1000)
Ext.Manager3D_CloseResult("M");

// estimate intensity
run("3D Intensity Measure", "objects=Classified signal=" + t1Stem);
updateResults();
saveAs("Results", outputDir + "intensities_" + t1Stem + ".csv");

// clean up after image 1
run("Clear Results");
selectWindow("Trainable Weka Segmentation v4.0.0");
close();
selectImage(t1WorkingID);
close();
selectImage(t1ClassifiedID);
close();

// image 2, essentially repeat
selectImage(t2InputID);
run("Duplicate...", "duplicate");
t2WorkingID = getImageID();
run("Subtract Background...", "rolling=50 stack");
run("Enhance Contrast...", "saturated=0.35 use");
run("Trainable Weka Segmentation 3D");
wait(2000);
call("trainableSegmentation.Weka_Segmentation.loadClassifier", classifierPath);
wait(1000);
call("trainableSegmentation.Weka_Segmentation.getResult");
waitForUser("Check segmentation", "Please check classification before proceeding.");

// intensity computation
run("Clear Results");
selectWindow("Classified image");
t2ClassifiedID = getImageID();
run("8-bit");
run("3D Manager");
Ext.Manager3D_AddImage();
wait(1000)
Ext.Manager3D_SelectAll();
wait(1000)
Ext.Manager3D_Measure();

// save result, should contain both image 1 and 2
wait(1000)
Ext.Manager3D_SaveResult("M",outputDir + "ObjectDims_" + t2Stem + ".csv");
wait(1000)
Ext.Manager3D_CloseResult("M");
run("3D Intensity Measure", "objects=Classified signal=" + t2Stem);
updateResults();
saveAs("Results", outputDir + "intensities_" + t2Stem + ".csv");

run("Clear Results");
selectWindow("Trainable Weka Segmentation v4.0.0");
close();
selectImage(t2WorkingID);
close();
selectImage(t2ClassifiedID);
close();