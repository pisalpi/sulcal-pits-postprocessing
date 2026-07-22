% filter possible false positives and false negatives according to the "optimal" DPF threshold
% minimum dpf to consider a sp within an areal: mean minus SD of the dpf of the subjects with one and only one sp

clear; clc


% build a table containing a vector of the occurrence of each cluster/areal at each vertex
% specify the output file of the group watershed for the left hemisphere (it will prompt you, no need to type it here)

[archivo, ruta] = uigetfile('*.tex', 'CHOOSE THE GROUP WATERSHED OUTPUT'); %%% lets you pick it without having to type it
output_tex = [ruta archivo];

% define the path of the FS database:
fsdatabase = uigetdir('/', 'Choose the freesurfer directory');

% define the subjects
[participantes path] = uigetfile('*.txt', 'choose the subjects txt file');

Sujetos = [path participantes];


opciones = {'Left', 'Right'};
[lado, ~] = listdlg('PromptString', 'choose hemisphere', 'SelectionMode', 'single', 'ListString', opciones);

switch lado
    case 1
        hemisferio = 'lh'
    case 2
        hemisferio = 'rh'
end

% extract the cluster/areal value for each vertex of the output
% remove the clusters that have no vertices

Cl = read_texBrainvisa(output_tex);   

h.clusters = Cl.Values; % areal value at each vertex
NCl = max(h.clusters); % number of clusters (valid and invalid)

% pick the valid areals (exclude the ones with no vertices):


noval = []; % collects the invalid areals
for j = 1:NCl
  vertex_areal = Cl.Values == j;
  if max(vertex_areal) == 0;
   noval = horzcat(noval, j);
  end
end

numero_clusters = 1:NCl;
clusters_validos = setdiff(numero_clusters, noval);

Nareals = length(clusters_validos);


% define the number of vertices and the number of subjects
Nv = size(h.clusters, 1); % number of vertices


Ids = textread(Sujetos, '%s');
Ns = size(Ids, 1); % number of subjects



% create an empty matrix to store the presence/absence vectors of sp at each vertex for each subject


presencia_sp = zeros(Ns, Nv);


% for each subject, load the sp presence/absence vector
	

for i = 1:Ns; 

	suj = deblank(Ids{i});

	% load the file with the presence/absence of a sulcal pit at each vertex of the template

	
	suj_sp = load([fsdatabase filesep suj filesep 'surf/' hemisferio '.sucal_pits_binar_fsavg']);

	presencia_sp(i,:) = suj_sp';
end


% the presencia_sp file has one subject per row and each column is a vertex


% build a matrix of the dpf of each subject at each vertex


dpf_vertice = zeros(Ns, Nv);

	% for each subject, load the dpf vector at each vertex

for i = 1:Ns; 
	suj = deblank(Ids{i});
	suj_DPF = load([fsdatabase filesep suj filesep 'surf/' hemisferio '.DPF_fsavg.txt']);
	dpf_vertice(i,:) = suj_DPF';
end

% the dpf_vertice matrix contains the DPF of each vertex (columns) of the whole brain for each subject (rows)



% we will collect the "threshold" dpf of each areal
dpf_optimo_areal = zeros(Nareals, 1);

% prepare the matrices to store the metrics
frecuencia = zeros(Ns, Nareals);
dpf_media = zeros(Ns, Nareals);
dpf_max = zeros(Ns, Nareals);

% iterate through the VALID clusters/areals (it's the same thing)

for areal = clusters_validos;   
    DPF_UNO = [];
    vertices = find(h.clusters == areal);
    for sujeto = 1:Ns
        sp = presencia_sp(sujeto, vertices);
        dpf = dpf_vertice(sujeto, vertices) .* sp;
       
            if sum(sp) == 1;
             DPF_UNO = horzcat(DPF_UNO, sum(dpf));  
            end
    end
    valordpf_critico = mean(DPF_UNO) - std(DPF_UNO);
  dpf_optimo_areal(find(clusters_validos == areal), 1) = valordpf_critico;
%end

% build the final variable, keeping only the sp with dpf above
% the critical value
num_areal_filtrado = zeros(Ns, 1);
mean_dpf_areal_filtrado = zeros(Ns, 1);
max_dpf_areal_filtrado = zeros(Ns, 1);

ALLdpf_areal_filtrado = []; % collects all the dpf values of the sp of a subject in the areal

for sujeto = 1:Ns
        vertice_sp_areal = find(presencia_sp(sujeto, vertices));
        dpf_areal = dpf_vertice(sujeto, vertices); 
        for ver_sp = vertice_sp_areal;
            if dpf_areal(ver_sp) >= valordpf_critico
                num_areal_filtrado(sujeto, 1) = num_areal_filtrado(sujeto, 1) + 1;
                ALLdpf_areal_filtrado = horzcat(ALLdpf_areal_filtrado, dpf_areal(ver_sp));
                              
            end
        end
        % if there is no sp, set the dpf to NaN (zero would be a valid value)
        if num_areal_filtrado(sujeto, 1) == 0;
            mean_dpf_areal_filtrado(sujeto, 1) = NaN;
            max_dpf_areal_filtrado(sujeto, 1) = NaN;
        else
            mean_dpf_areal_filtrado(sujeto, 1) = mean(ALLdpf_areal_filtrado);
            max_dpf_areal_filtrado(sujeto, 1) = max(ALLdpf_areal_filtrado);
        end
        % reset ALLdpf for the next subject:
        ALLdpf_areal_filtrado = [];
end

indice_areal = find(clusters_validos == areal); % find the index of the areal)
frecuencia(:, indice_areal) = num_areal_filtrado;
dpf_media(:, indice_areal) = mean_dpf_areal_filtrado;
dpf_max(:, indice_areal) = max_dpf_areal_filtrado; 

end % end of the loop over valid areals

% write the result to tables

% frequencies:

nombre_variables_freq = cell(1, Nareals);
for i = 1:Nareals
    nombre_variables_freq{i} = ['num' num2str(clusters_validos(i))];
end
tabla_freq = [Ids, array2table(frecuencia)];
tabla_freq.Properties.VariableNames = [cellstr('subject'), nombre_variables_freq];
[result_freq, ruta_freq] = uiputfile('h.freq_MSDfilteredMSD.txt', 'define output file for sp frequency per areal');
writetable(tabla_freq, [ruta_freq result_freq]);

% maximum dpf

nombre_variables_dpfmax = cell(1, Nareals);
for i = 1:Nareals
    nombre_variables_dpfmax{i} = ['dpf_max' num2str(clusters_validos(i))];
end
tabla_dpfmax = [Ids, array2table(dpf_max)];
tabla_dpfmax.Properties.VariableNames = [cellstr('subject'), nombre_variables_dpfmax];
[result_dpfmax, ruta_dpfmax] = uiputfile('h.maxDPF_filteredMSD.txt', 'define output file for maximum sp dpf per areal');
writetable(tabla_dpfmax, [ruta_dpfmax result_dpfmax]);


% mean dpf

nombre_variables_dpfmedia = cell(1, Nareals);
for i = 1:Nareals
    nombre_variables_dpfmedia{i} = ['dpf_media' num2str(clusters_validos(i))];
end
tabla_dpfmedia = [Ids, array2table(dpf_media)];
tabla_dpfmedia.Properties.VariableNames = [cellstr('subject'), nombre_variables_dpfmedia];
[result_dpfmedia, ruta_dpfmedia] = uiputfile('h.meanDPF_filteredMSD.txt', 'define output file for mean sp dpf per areal');
writetable(tabla_dpfmedia, [ruta_dpfmedia result_dpfmedia]);

% also write a table with the critical dpf for each areal

filtro = array2table([clusters_validos', dpf_optimo_areal]);
filtro.Properties.VariableNames = {'areal', 'dpf'};
[resultado_filtro, ruta_filtro] = uiputfile('critical_dpf_value.csv', 'define output file with the minimum dpf value per areal');
writetable(filtro, [ruta_filtro, resultado_filtro]);


disp(' !!!!!!!!!!!!!!!!!!!!!!!!!!  ');
disp('    !!!!!!!!!!!!!!!!!        ');
disp('         00000000            ');
disp('         ********            ');
disp('Number of valid areals= ');
disp(Nareals);
