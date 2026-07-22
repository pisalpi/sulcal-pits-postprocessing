% script to change to uppercase, in the DPF table, the variable names when
% the same has been done in the frequency table (when choosing the threshold percentage)

% choose the file with the number of sp and the one with DPF for each parcel (each line is a
% subject, each column a parcel)

[archivo_frec, ruta_frec] = uigetfile('*.csv', 'Choose the frequency-at-percentage-of-sp file');
fichero_frec = [ruta_frec archivo_frec];

[archivo_dpf, ruta_dpf] = uigetfile('*.txt', 'Choose the max. DPF file');
fichero_dpf = [ruta_dpf, archivo_dpf]


A = readtable(fichero_frec);
B = readtable(fichero_dpf);


% Get the size of the tables
[numFilas, numColumnas] = size(A);

% Create a new table with the updated variable names
newB = B;

% Go through all the cells of the first row of A
for columna = 1:numColumnas
    % Check if the corresponding variable name in A starts with "NUM"
    nombreVariableA = A.Properties.VariableNames{columna};
    if strncmp(nombreVariableA, 'NUM', 3)  % use strncmp and not strncmpi to be case sensitive
        % Get the variable name in B
        nombreVariableB = B.Properties.VariableNames{columna};
        % Create the new variable name with the "MAXDPF" prefix
        nuevoNombreVariableB = regexprep(nombreVariableB, '^dpf_max(\d+)$', 'MAX_DPF$1');
        % Rename the variable in the new table newB
        newB.Properties.VariableNames{columna} = nuevoNombreVariableB;
    end
end

% Save the new table to a file
[resultado, path] = uiputfile('maxDPF_percent.csv', 'CHOOSE DESTINATION FILE');
writetable(newB, fullfile(path, resultado));
