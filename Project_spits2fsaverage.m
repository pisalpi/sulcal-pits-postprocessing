% Script to read the smoothed sulcal pits (extracted from the FS mesh converted to BV) and project them onto fsaverage. You need to specify the FS and BV directory paths and the subject list

clear; clc

fsdir = '/media/analysis/usr/psalgadop/negative_symptoms/FS';
bvdir = '/media/analysis/usr/psalgadop/negative_symptoms/BV';
[archivo_sujs, ruta] = uigetfile('*.txt', 'choose the subjects file');
IdFile = [ruta archivo_sujs];
Ids = textread(IdFile, '%s');
Ns = size(Ids, 1);

% left hemisphere

for i = 1:Ns
	subjId = deblank(Ids{i});
	lh.pits = [bvdir filesep 'subjects' filesep subjId filesep 't1mri' filesep 'default_acquisition' filesep 'default_analysis' filesep 'segmentation' filesep 'mesh' filesep 'surface_analysis' filesep subjId '_Lwhite_pits_smooth.gii'];
	lh.datos = gifti(lh.pits);    
    p = lh.datos.cdata;
a = [fsdir filesep subjId filesep 'surf'];
cd (a)
%fileID = fopen([fsdir filesep subjId 'surf' filesep 'lh.spits.txt'],'w'); 
fileID = fopen('lh.spits.txt', 'w');
fprintf(fileID, '%d\n', p);
fclose(fileID);
end


% projection onto fsaverage
for i = 1:Ns
    subjId = deblank(Ids{i});
    lhsurf = [fsdir filesep subjId filesep 'surf' filesep 'lh.pial']; 
    [vertex_coords, faces] = read_surf(lhsurf);
    Nfaces = size(faces, 1);
    lh.spits = [fsdir filesep subjId filesep 'surf' filesep 'lh.spits.txt']; % txt file created in the previous block;
    lh.s_pits = load(lh.spits);

lhpits = [fsdir filesep subjId filesep 'surf' filesep 'lh.spits'];    
save_char(lhpits, lh.s_pits, Nfaces);


cad = ['mris_preproc --s ' subjId ' --target fsaverage --hemi lh --meas spits --out ' fsdir filesep subjId filesep 'surf' filesep 'lh.spits.reg.fsaverage.mgh'];
system(cad);
end


% right hemisphere

for i = 1:Ns
	subjId = deblank(Ids{i});
	rh.pits = [bvdir filesep 'subjects' filesep subjId filesep 't1mri' filesep 'default_acquisition' filesep 'default_analysis' filesep 'segmentation' filesep 'mesh' filesep 'surface_analysis' filesep subjId '_Rwhite_pits_smooth.gii'];
	rh.datos = gifti(rh.pits);    
    p = rh.datos.cdata;
a = [fsdir filesep subjId filesep 'surf'];
cd (a)
%fileID = fopen([fsdir filesep subjId 'surf' filesep 'rh.spits.txt'],'w'); 
fileID = fopen('rh.spits.txt', 'w');
fprintf(fileID, '%d\n', p);
fclose(fileID);
end


% projection onto fsaverage
for i = 1:Ns
    subjId = deblank(Ids{i});
    rhsurf = [fsdir filesep subjId filesep 'surf' filesep 'rh.pial']; 
    [vertex_coords, faces] = read_surf(rhsurf);
    Nfaces = size(faces, 1);
    rh.spits = [fsdir filesep subjId filesep 'surf' filesep 'rh.spits.txt']; % txt file created in the previous block;
    rh.s_pits = load(rh.spits);

rhpits = [fsdir filesep subjId filesep 'surf' filesep 'rh.spits'];    
save_char(rhpits, rh.s_pits, Nfaces);


cad = ['mris_preproc --s ' subjId ' --target fsaverage --hemi rh --meas spits --out ' fsdir filesep subjId filesep 'surf' filesep 'rh.spits.reg.fsaverage.mgh'];
system(cad);
end
