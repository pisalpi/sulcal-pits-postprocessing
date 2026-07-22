# Guide for sulcal pits analysis #
Steps to perform the sulcal pits analysis as described in the article "Sulcal pits analysis implicates the left inferior frontal cortex as a possible neurodevelopmental marker for negative symptoms"

Requires the use of the software:
- Freesurfer (https://surfer.nmr.mgh.harvard.edu/)
- BrainVisa (https://brainvisa.info/web/)
- Matlab [Note: the scripts were made for Matlab version R2015b, later versions may require some changes], together with SPM scripts (https://www.fil.ion.ucl.ac.uk/spm/)

Requires having applied the Freesurfer (FS) `recon_all` pipeline and having a txt file with the subjects' ID codes (as they appear in the FS outputs)

## steps ##

1. Create a folder that will serve as the BrainVisa (BV) database [In BrainVisa, set this folder as the BV database] and inside it a subfolder called "subjects".

2. If it does not exist, copy into the Freesurfer analysis folder where the individual outputs are located, the fsaverage folder found in the subjects folder of the Freesurfer (FS) HOME:
    ```bash
    cp -R ${FREESURFER_HOME}/subjects/fsaverage path_to_folder_FS
    ```
    [In BrainVisa, set folder_FS as a database of type Freesurfer]

3. Import the individual Freesurfer (FS) meshes into BrainVisa (BV):  
    > [BrainVisa]: Freesurfer > Import  

    **IMPORTANT**: check "DON'T USE IT" in the "use morphologist" box

4. Convert the FS meshes to BV using the Matlab script `Convert_FS_surfaces_to_BV.m` (this creates the corresponding mesh folder with the imported meshes in each subject's folder within the BV database)
You need to change the FS (`fsdir`) and BV (`bvdir`) directories in the script, as well as the subjects' ID file

5. Update the BV databases
    > [BrainVisa]: DataManagement > Update Database

6. Calculate the sample values for mesh area and fiedler length
    > [BrainVisa]: cortical surface > anatomy > morphometry

7. Perform the sulcal pits extraction
    > [BrainVisa]: cortical surface > anatomy > Sulcal Pits Extraction  
	(in "iterate" use the green symbol to select the white matter meshes created in *step 4*).

    ENTER YOUR OWN AREA AND FIEDLER LENGTH VALUES calculated in step 6.  
    When finished, update the database again

8. Smooth the sulcal pits
    > [BrainVisa]: cortical surface > anatomy > tools > Pits texture smoothing  
	(use the green symbol and "iterate" to select the sulcal pits files; leave the parameters at their default values)  

    When finished, update the database again

9. Transform the FS `fsaverage` template into a BV file using the Matlab script `convert_templateFS_to_BV.m`

	You need to change the FS (`fsdir`) and BV (`bvdir`) directories in the script

10. Project the smoothed sulcal pits onto the sphere using the Matlab script `Project_spits2fsaverage.m`

    You need to change the FS (`fsdir`) and BV (`bvdir`) directories in the script, and provide the subjects' ID file when prompted

11. For each subject, project the non-smoothed sulcal pits onto the sphere, extract the value vector and binarize it, so that you obtain for each subject a vector indicating the presence (1) or absence (0) of a sulcal pit at each vertex in the space of the group watershed output (i.e., with the same coordinates as fsaverage): use the Matlab script `Project_nospits2fsaverage.m`

    You need to change the FS (`fsdir`) and BV (`bvdir`) directories in the script, and provide the subjects' ID file when prompted

12. For each subject, extract the DPF value at each vertex (calculated by BrainVisa when extracting the pits) and project it onto the fsaverage space using the script `Estimate_DPF.m`

13. Create the group density map (sum of the individual ones) and convert it to a BV-compatible file. At the same time, also create the inverted matrix (zeros on the cortex, ones on the midbrain), which will be used as a mask in the group watershed analysis: use the Matlab script `SP_Density_map.m`

    You need to give the script the FS path and provide the subjects' ID txt file when prompted  
    Requires the function `save_texBrainvisa.m`, make sure it is on the MATLAB path.

14. Perform the group watershed analysis:
     > [BrainVisa]: cortical surface > anatomy > group > Group Watershed  
	(Select using the folder icon. For the template, provide the white matter file created in step 9, and as the density texture, the one created in step 13 (same for the mask); as basins_texture you need to specify the output name with the .tex extension.)

15. Filter the sulcal pits by an optimal DPF per areal (each parcel obtained in the previous step). You will obtain the "optimal" DPF value for each areal, based on which any detected sp will be considered a false positive if it does not exceed this DPF threshold. We calculate the threshold based on the DPF values of the subjects who have one and only one sulcal pit in the areal, and set the threshold at one standard deviation below their mean. Use the Matlab script `MSD_filter_by_DPF.m`

    It creates txt files for frequency, maximum DPF and mean DPF (this last one will not be used in the present analysis)

16. Select the areals to include in the analysis according to incidence percentage (to avoid including areals in which only a small percentage of individuals have a sulcal pit) using the Matlab script `Select_freq_by_percent.m`, which will capitalize the name of the areals that meet the criterion of containing a minimum incidence of the percentage you specify when prompted (for example, if you enter 60, it will only capitalize the name of the areals in which at least 60% of subjects have a sulcal pit within them).

    When prompted, you will need to provide the frequency txt file created in the previous step and specify the percentage

17. Apply the selection of areals to include to the DPF file: Capitalize the names of the variables in the maximum DPF file for the areals selected according to percentage: Script `Select_maxDPF.m`
When prompted, you need to provide as input the frequency file whose variables already have their names capitalized (the one created in *step 16*) and the maximum DPF file created in *step 15*



You can now proceed with any statistical analyses you consider appropriate using the measurements obtained. To meet the selection criteria based on incidence percentage, use only the variables whose names (in both the frequency file and the DPF file) have been changed to uppercase.
---

Pilar Salgado-Pineda  
FIDMAG Research Foundation - CIBERSAM-ISCIII  
psalgado@fidmag.org  

