% script to select the columns in which at least the chosen percentage of subjects has a value greater than zero


[archivo, ruta] = uigetfile('*.txt', 'Choose the frequencies file');
fichero = [ruta archivo];


prompt = 'Specify the percentage ';
percent = input(prompt);
tantoporciento = percent / 100;

% Read the CSV file
data = readtable(fichero);

columnasVar = data.Properties.VariableNames; % Get the column names

% Filter the columns that meet the conditions
columnasSeleccionadas = {};
for i = 1:numel(columnasVar)
    columnaActual = columnasVar{i};
    if strncmp(columnaActual, 'num', 3) % Check if the first three characters are "num"
        valoresColumna = data.(columnaActual);
        porcentajeMayorCero = sum(valoresColumna > 0) / numel(valoresColumna);
        if porcentajeMayorCero >= tantoporciento % Because we want at least X% of the values to be greater than zero
            columnasSeleccionadas{end + 1} = columnaActual;
        end
    end
end

if ~isempty(columnasSeleccionadas)
    % Change the names of the selected columns
    nuevosNombres = regexprep(columnasSeleccionadas, '^num(\d+)$', 'NUM$1');

    % Update the column names in the original file or in a copy
    data.Properties.VariableNames(columnasSeleccionadas) = nuevosNombres;

    % Save the modified file
    [resultado, rutaSalida] = uiputfile('freq_percent.csv', 'Choose the file to save the selected columns to');
    if resultado ~= 0 % Check that an output file was chosen
        nuevoFichero = fullfile(rutaSalida, resultado);
        writetable(data, nuevoFichero, 'Delimiter', ',');
        disp('File saved successfully.');
    else
        disp('No output file was selected.');
    end
else
    disp('There are no columns that meet the condition.');
end
