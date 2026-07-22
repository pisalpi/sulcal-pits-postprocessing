% Script to read the non-smoothed sulcal pits and project them onto fsaverage
% You need to specify the FS and BV directory paths and the subject list

clear; clc

fsdir = '/media/analysis/usr/psalgadop/negative_symptoms/FS';
bvdir = '/media/analysis/usr/psalgadop/negative_symptoms/BV';
[archivo_sujs, ruta] = uigetfile('*.txt', 'choose subjects file')
IdFile = [ruta archivo_sujs];

Ids = textread(IdFile, '%s');


% left hemisphere

Ns = size(Ids, 1);
for i = 1:Ns
	subjId = deblank(Ids{i});
	lh.pits = [bvdir filesep 'subjects' filesep subjId filesep 't1mri' filesep 'default_acquisition' filesep 'default_analysis' filesep 'segmentation' filesep 'mesh' filesep 'surface_analysis' filesep subjId '_Lwhite_pits.gii'];
	lh.datos = gifti(lh.pits);
    p = lh.datos.cdata;
a = [fsdir filesep subjId filesep 'surf'];
cd (a)
 
fileID = fopen('lh.nospits.txt', 'w');
fprintf(fileID, '%d\n', p);
fclose(fileID);
end

% projection onto fsaverage:


for i = 1:Ns
    subjId = deblank(Ids{i});
    lhsurf = [fsdir filesep subjId filesep 'surf' filesep 'lh.pial']; 
    [vertex_coords, faces] = read_surf(lhsurf);
%
%
   Nfaces = size(faces, 1);
    lh.nospits = [fsdir filesep subjId filesep 'surf' filesep 'lh.nospits.txt']; % txt file created in the previous block;
    lh.s_pits = load(lh.nospits);

lhpits = [fsdir filesep subjId filesep 'surf' filesep 'lh.nospits'];    
save_char(lhpits, lh.s_pits, Nfaces);

%
cad = ['mris_preproc --s ' subjId ' --target fsaverage --hemi lh --meas nospits --out ' fsdir filesep subjId filesep 'surf' filesep 'lh.nospits.reg.fsaverage.mgh'];
system(cad);


% from lh.nospits.reg.fsaverage.mgh we extract the vector that defines whether or not there is a sulcal pit at each vertex, and we binarize it so that 1 means presence and 0 means absence, which we save in the text file "lh.sulcal_pits_binar_fsavg"

imagen = [fsdir filesep subjId filesep 'surf' filesep 'lh.nospits.reg.fsaverage.mgh'];
interpoled_sp = load_mgh(imagen);
binar_sp = logical(interpoled_sp); % another way would be binar_sp = interpoled_sp ~= 0;

fileID = fopen([fsdir filesep subjId filesep 'surf' filesep 'lh.sulcal_pits_binar_fsavg'], 'w'); 
fprintf(fileID, '%d\n', binar_sp);
fclose(fileID);
end

% right hemisphere

Ns = size(Ids, 1);
for i = 1:Ns
	subjId = deblank(Ids{i});
	rh.pits = [bvdir filesep 'subjects' filesep subjId filesep 't1mri' filesep 'default_acquisition' filesep 'default_analysis' filesep 'segmentation' filesep 'mesh' filesep 'surface_analysis' filesep subjId '_Rwhite_pits.gii'];
	rh.datos = gifti(rh.pits);
    p = rh.datos.cdata;
a = [fsdir filesep subjId filesep 'surf'];
cd (a)
 
fileID = fopen('rh.nospits.txt', 'w');
fprintf(fileID, '%d\n', p);
fclose(fileID);
end

% projection onto fsaverage:


for i = 1:Ns
    subjId = deblank(Ids{i});
    rhsurf = [fsdir filesep subjId filesep 'surf' filesep 'rh.pial']; 
    [vertex_coords, faces] = read_surf(rhsurf);
%
%
   Nfaces = size(faces, 1);
    rh.nospits = [fsdir filesep subjId filesep 'surf' filesep 'rh.nospits.txt']; % txt file created in the previous block;
    rh.s_pits = load(rh.nospits);

rhpits = [fsdir filesep subjId filesep 'surf' filesep 'rh.nospits'];    
save_char(rhpits, rh.s_pits, Nfaces);

%
cad = ['mris_preproc --s ' subjId ' --target fsaverage --hemi rh --meas nospits --out ' fsdir filesep subjId filesep 'surf' filesep 'rh.nospits.reg.fsaverage.mgh'];
system(cad);


% from rh.nospits.reg.fsaverage.mgh we extract the vector that defines whether or not there is a sulcal pit at each vertex, and we binarize it so that 1 means presence and 0 means absence, which we save in the text file "rh.sulcal_pits_binar_fsavg"

imagen = [fsdir filesep subjId filesep 'surf' filesep 'rh.nospits.reg.fsaverage.mgh'];
interpoled_sp = load_mgh(imagen);
binar_sp = logical(interpoled_sp); % another way would be binar_sp = interpoled_sp ~= 0;

fileID = fopen([fsdir filesep subjId filesep 'surf' filesep 'rh.sulcal_pits_binar_fsavg'], 'w'); 
fprintf(fileID, '%d\n', binar_sp);
fclose(fileID);
end
