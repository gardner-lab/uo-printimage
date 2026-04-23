function processSTL(folderPath, outputPath)
% Usage
% 
% Voxelize one print manually to set parameters. This includes 
% power settings, size, and aspect ratio. 
% 
% Then call:
% batch_voxelize_folder(stlfolderpath, outputmatpath)
%
% This will save the state and waveform as batches.
% .mat states can then be loaded in and printed without 
% revoxelising
%
files = dir(fullfile(folderPath, '*.stl'));

for i = 1:length(files)
    fullFilePath = fullfile(files(i).folder, files(i).name);
    
    % Create output .mat filename
    [~, name, ~] = fileparts(files(i).name);
    outputFile = fullfile(outputPath, [name '.mat']);
    
    batch_voxelize_stls(fullFilePath, outputFile);
end

end