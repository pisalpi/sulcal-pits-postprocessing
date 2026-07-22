% script to create the group density map of the sulcal pits and the mask, and convert them to BV

% indicate the path to the Freesurfer analysis and the txt file containing
% the subject codes

FSDatabase = '/media/analysis/usr/psalgadop/negative_symptoms/FS';

[archivosuj, rutasuj] = uigetfile('*.txt', 'select the subjects file');
Sujetos = [rutasuj archivosuj];

Ids = textread(Sujetos, '%s');



% left hemisphere

Ns = size(Ids, 1);
for i = 1:Ns;
    sujId = deblank(Ids{i});
    [vol, M, mr_par, volsz] = load_mgh([FSDatabase filesep sujId filesep 'surf' filesep 'lh.spits.reg.fsaverage.mgh']);
    if i == 1
        LsumaPits = vol;
    else
        LsumaPits = LsumaPits + vol;
    end
end

fileID = fopen('lh.suma.spits_fsavg.txt', 'w');
fprintf(fileID, '%d\n', LsumaPits);
fclose(fileID);


% now we apply the save_texBrainvisa function to save the density map
% in a "tex" texture that is recognizable by BrainVisa; for
% this we need to convert the previous output vector into a
% structure array with the fields Datatype and Values:

vector_Ldensidad_fsavg = load('lh.suma.spits_fsavg.txt');
Ldensidad_fsavg.Datatype = 'float32';
Ldensidad_fsavg.Values = vector_Ldensidad_fsavg;
[Lresultado Lruta] = uiputfile('lh.SP_density_fsavg_BV.tex', 'CHOOSE DESTINATION FILE for LEFT')


save_texBrainvisa(Ldensidad_fsavg, [Lruta Lresultado], 'binar'); % this is the density tex file that will be given to BV
%return;

% build the mask for the group watershed analysis:
% !!it has to be made inverse (zeros in the cortex) for it to work:
valores = vector_Ldensidad_fsavg == 0;
Lmascara_inv.Values = valores;
Lmascara_inv.Datatype = 'float32';
[Lmascara Lrutamascara] = uiputfile('lh.mask_WS_fsinv.tex', 'CHOOSE DESTINATION FILE for the LEFT MASK')
save_texBrainvisa(Lmascara_inv, [Lrutamascara Lmascara], 'binar');

% right hemisphere


Ns = size(Ids, 1);
for i = 1:Ns;
    sujId = deblank(Ids{i});
    [vol, M, mr_par, volsz] = load_mgh([FSDatabase filesep sujId filesep 'surf' filesep 'rh.spits.reg.fsaverage.mgh']);
    if i == 1
        RsumaPits = vol;
    else
        RsumaPits = RsumaPits + vol;
    end
end

fileID = fopen('rh.suma.spits_fsavg.txt', 'w');
fprintf(fileID, '%d\n', RsumaPits);
fclose(fileID);


% now we apply the save_texBrainvisa function to save the density map
% in a "tex" texture that is recognizable by BrainVisa; for
% this we need to convert the previous output vector into a
% structure array with the fields Datatype and Values:

vector_Rdensidad_fsavg = load('rh.suma.spits_fsavg.txt');
Rdensidad_fsavg.Datatype = 'float32';
Rdensidad_fsavg.Values = vector_Rdensidad_fsavg;
[Rresultado Rruta] = uiputfile('rh.SP_density_fsavg_BV.tex', 'CHOOSE DESTINATION FILE for RIGHT')


save_texBrainvisa(Rdensidad_fsavg, [Rruta Rresultado], 'binar'); % this is the density tex file that will be given to BV
%return;

% build the mask for the group watershed analysis:
% !!it has to be made inverse (zeros in the cortex) for it to work:
valores = vector_Rdensidad_fsavg == 0;
Rmascara_inv.Values = valores;
Rmascara_inv.Datatype = 'float32';
[Rmascara Rrutamascara] = uiputfile('rh.mask_WS_fsinv.tex', 'CHOOSE DESTINATION FILE for the RIGHT MASK')
save_texBrainvisa(Rmascara_inv, [Rrutamascara Rmascara], 'binar');
