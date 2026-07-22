% Script to read the DPF values in the subject's original space and project them onto fsaverage

clear; clc

% ADD PATH AND SUBPATH /media/analysis/usr/psalgadop/scripts_comandos/matlab/

fsdir = '/media/analysis/usr/psalgadop/negative_symptoms/analisis_sp2025/FS';
bvdir = '/media/analysis/usr/psalgadop/negative_symptoms/analisis_sp2025/BV';
[archivo_sujs, ruta] = uigetfile('*.txt', 'choose subjects file')
IdFile = [ruta archivo_sujs];
Ids = textread(IdFile, '%s');




% left hemisphere:

Ns = size(Ids, 1);
for i = 1:Ns
	subjId = deblank(Ids{i});
	profund = [bvdir filesep 'subjects' filesep subjId filesep 't1mri' filesep 'default_acquisition' filesep 'default_analysis' filesep 'segmentation' filesep 'mesh' filesep 'surface_analysis' filesep subjId '_Lwhite_DPF.gii'];
	Ldatos = gifti(profund);
    pL = Ldatos.cdata;
    % avoid non-cortical sp
    label = read_label(subjId, 'lh.cortex');
    indice_cortex = label(:,1);
    % Create masked vector
    pL_masked = zeros(size(pL));
    pL_masked(indice_cortex + 1) = pL(indice_cortex + 1); % +1 because matlab indexes from 1
    a = [fsdir filesep subjId filesep 'surf'];
    cd (a)
    file_id = fopen('lh.DPF_original.txt', 'w'); % txt file with the dpf value at each vertex in the original space
    fprintf(file_id, '%d\n', pL_masked);
    fclose(file_id);

end

% projection onto fsaverage:


for i = 1:Ns
    subjId = deblank(Ids{i});
    lhsurf = [fsdir filesep subjId filesep 'surf' filesep 'lh.pial']; 
    [vertex_coords, faces] = read_surf(lhsurf);

    Nfaces = size(faces, 1);
    lh.DPF_original = [fsdir filesep subjId filesep 'surf' filesep 'lh.DPF_original.txt']; % txt file created in the previous block;
    lh_DPF = load(lh.DPF_original); 

lhDPF = [fsdir filesep subjId filesep 'surf' filesep 'lh.DPF_original'];    
save_char(lhDPF, lh_DPF, Nfaces);



cad = ['mris_preproc --s ' subjId ' --target fsaverage --hemi lh --meas DPF_original --out ' fsdir filesep subjId filesep 'surf' filesep 'lh.DPF_reg.fsaverage.mgh'];
system(cad);



% extract the dpf value at each vertex in fsaverage space

imagen = [fsdir filesep subjId filesep 'surf' filesep 'lh.DPF_reg.fsaverage.mgh'];
valorDPF = load_mgh(imagen);

fileID = fopen([fsdir filesep subjId filesep 'surf' filesep 'lh.DPF_fsavg.txt'], 'w'); 
fprintf(fileID, '%d\n', valorDPF);
fclose(fileID);

end


% right hemisphere:

Ns = size(Ids, 1);
for i = 1:Ns
	subjId = deblank(Ids{i});
	profund = [bvdir filesep 'subjects' filesep subjId filesep 't1mri' filesep 'default_acquisition' filesep 'default_analysis' filesep 'segmentation' filesep 'mesh' filesep 'surface_analysis' filesep subjId '_Rwhite_DPF.gii'];
	Rdatos = gifti(profund);
    pR = Rdatos.cdata;
    % avoid non-cortical sp
    label = read_label(subjId, 'rh.cortex');
    indice_cortex = label(:,1);
    % Create masked vector
    pR_masked = zeros(size(pR));
    pR_masked(indice_cortex + 1) = pR(indice_cortex + 1); % +1 because matlab indexes from 1
    a = [fsdir filesep subjId filesep 'surf'];
    cd (a)
    file_id = fopen('rh.DPF_original.txt', 'w'); % txt file with the dpf value at each vertex in the original space (saved in the surf folder of the FS database)
    fprintf(file_id, '%d\n', pR_masked);
    fclose(file_id);

end

% projection onto fsaverage:


for i = 1:Ns
    subjId = deblank(Ids{i});
    rhsurf = [fsdir filesep subjId filesep 'surf' filesep 'rh.pial']; 
    [vertex_coords, faces] = read_surf(rhsurf);

    Nfaces = size(faces, 1);
    rh.DPF_original = [fsdir filesep subjId filesep 'surf' filesep 'rh.DPF_original.txt']; % txt file created in the previous block;
    rh_DPF = load(rh.DPF_original); 

rhDPF = [fsdir filesep subjId filesep 'surf' filesep 'rh.DPF_original'];    
save_char(rhDPF, rh_DPF, Nfaces);



cad = ['mris_preproc --s ' subjId ' --target fsaverage --hemi rh --meas DPF_original --out ' fsdir filesep subjId filesep 'surf' filesep 'rh.DPF_reg.fsaverage.mgh'];
system(cad);



% extract the dpf value at each vertex in fsaverage space

imagen = [fsdir filesep subjId filesep 'surf' filesep 'rh.DPF_reg.fsaverage.mgh'];
valorDPF = load_mgh(imagen);

fileID = fopen([fsdir filesep subjId filesep 'surf' filesep 'rh.DPF_fsavg.txt'], 'w'); 
fprintf(fileID, '%d\n', valorDPF);
fclose(fileID);

end
