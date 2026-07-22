function Convert_FS_Surfaces_to_BV;
% Function
% FreeSurfer subjects directory
% Brainvisa database directory
% File containing the Ids you want to use

fsdir ='/media/analysis/usr/psalgadop/negative_symptoms/FS';
bvdir ='/media/analysis/usr/psalgadop/negative_symptoms/BV';
IdFile='/media/analysis/usr/psalgadop/negative_symptoms/uno.txt';
Ids = textread(IdFile,'%s');


% Loop along the subjects
Ns = size(Ids, 1);
for i = 1:Ns
    subjId = deblank(Ids{i});
    
    % ---- Converting FreeSurfer pial surfaces to BrainVISA
    outmeshL = FreeS_to_BrainV(bvdir, fsdir, subjId, 'lh', 'pial');
    outmeshR = FreeS_to_BrainV(bvdir, fsdir, subjId, 'rh', 'pial');
    outmeshL = FreeS_to_BrainV(bvdir, fsdir, subjId, 'lh', 'white');
    outmeshR = FreeS_to_BrainV(bvdir, fsdir, subjId, 'rh', 'white');
end

function outmesh = FreeS_to_BrainV(bvdir, fsdir, subjId, hemi, stype);

% Moving surfaces from FS space to BV space 
switch stype
    case 'pial'
        switch hemi
            case 'lh'
                surfgii = [bvdir filesep 'subjects' filesep subjId filesep 't1mri' filesep 'default_acquisition' filesep 'default_analysis' filesep 'segmentation' filesep 'mesh' filesep subjId '_Lhemi.gii'];
            case 'rh'
                surfgii = [bvdir filesep 'subjects' filesep subjId filesep 't1mri' filesep 'default_acquisition' filesep 'default_analysis' filesep 'segmentation' filesep 'mesh' filesep subjId '_Rhemi.gii'];
        end
    case 'white'
        switch hemi
            case 'lh'
                surfgii = [bvdir filesep 'subjects' filesep subjId filesep 't1mri' filesep 'default_acquisition' filesep 'default_analysis' filesep 'segmentation' filesep 'mesh' filesep subjId '_Lwhite.gii'];
            case 'rh'
                surfgii = [bvdir filesep 'subjects' filesep subjId filesep 't1mri' filesep 'default_acquisition' filesep 'default_analysis' filesep 'segmentation' filesep 'mesh' filesep subjId '_Rwhite.gii'];
        end
end
[pth, nm, ext] = fileparts(surfgii);
surfmesh = [pth filesep nm '.mesh'];


% Files
Imfile = [fsdir filesep subjId filesep 'tmp' filesep 'T1.nii'];
lhsurf = [fsdir filesep subjId filesep 'surf' filesep hemi '.' stype];
Taltransf = [fsdir filesep subjId filesep 'mri' filesep 'transforms' filesep 'talairach.lta'];

% Converting T1 to nifti format
cad = ['mri_convert -i ' fsdir filesep subjId filesep 'mri' filesep 'T1.mgz -o ' Imfile] ;
system(cad);

% Reading freesurfer white surface
[vertex_coords, faces] = read_surf(lhsurf);
Surfwl.SurfData.vertices= vertex_coords;
Surfwl.SurfData.faces= faces+1;


% Reading Talairach Transformation
% cras1 = textread(Taltransf,'%s',5,'headerlines',20);cras = char(cras1);cras = [str2num(cras(3,:))  str2num(cras(4,:)) str2num(cras(5,:))];
% Surfwl.SurfData.vertices =Surfwl.SurfData.vertices+repmat(cras,[size(Surfwl.SurfData.vertices,1) 1]); % adding RAS center
% Surfwl = freesCS2brainvisaCS(Surfwl,Imfile,'f2b'); % Converting to Brainvisa Coordinate system

% Computing Normals
Surfwl.SurfData.VertexNormals = patchnormals(Surfwl.SurfData);
in = Check_Points_Inside_Surface(Surfwl,Surfwl.SurfData.vertices(1,:) + Surfwl.SurfData.VertexNormals(1,:));
if in == 1; % Vertices outside hull surface
    Surfwl.SurfData.VertexNormals = Surfwl.SurfData.VertexNormals*-1; % Flip normals
end

% Saving the surface
[pth] = fileparts(surfmesh);
system(['mkdir -p ' pth]);
outmesh = save_mesh(Surfwl,surfmesh); %Saving the mesh
return

function varargout = freesCS2brainvisaCS(varargin);
%
% Syntax :
% Surf = freesCS2brainvisaCS(Surf,Imfile,ttype);
%
% This script move Surfaces in freesurfer coordinate system to Brainvisa 
% coordinate system.
%
% Input Parameters:
%   Surf   : Individual surface structure. Surface coordinates must be in
%             voxels
%   Imfile  : Image file in FreeSurfer space
%   ttype   : Transformation type(ie f2b: freesurfer to brainvisa, 
%                                    b2f: brainvisa to freesurfer)
%  
% Output Parameters:
%   Surfi    : Transformed Individual surface structure
%
% Related references:
%
% See also:  save_texBrainvisa
%__________________________________________________
% Authors:  Yasser Aleman Gomez
% Neuroimaging Department
% Cuban Neuroscience Center
% April 16th 2012
% Version $1.0

warning off;
if nargin <2
    error(' There are missing inputs');
    return;
end
Surf = varargin{1};
Imfile = varargin{2};
if nargin <3
    ttype = 'f2b';
else
    ttype = varargin{3};
end

if ischar(Imfile)
    V = spm_vol(Imfile);
elseif isstruct(Imfile)
    if isfield(Imfile,'mat')
        V = Imfile;
    else
        error('Invalid Image File or volume struct');
        return;
    end
else
    error('Invalid Image File or volume struct');
    return;
end

Mat = [1 0 0 -1;0 0 -1 V(1).dim(2);0 1 0 -1;0 0 0 1];
Ns = length(Surf);
switch ttype
    case 'f2b'
        for i = 1:Ns
            vertvox = (Mat*inv(V.mat)*[Surf(i).SurfData.vertices ones(size(Surf(i).SurfData.vertices,1),1)]')';
            Surf(i).SurfData.vertices = vertvox(:,1:3);
        end
    case 'b2f'
        for i = 1:Ns
            vertvox = (V.mat*inv(Mat)*[Surf(i).SurfData.vertices ones(size(Surf(i).SurfData.vertices,1),1)]')';
            Surf(i).SurfData.vertices = vertvox(:,1:3);
        end
end
varargout{1} = Surf;
return;

function [vertex_coords, faces] = read_surf(fname);
%
% [vertex_coords, faces] = read_surf(fname)
% reads a the vertex coordinates and face lists from a surface file
% note that reading the faces from a quad file can take a very long
% time due to the goofy format that they are stored in. If the faces
% output variable is not specified, they will not be read so it
% should execute pretty quickly.
%


%
% read_surf.m
%
% Original Author: Bruce Fischl
% CVS Revision Info:
%    $Author: nicks $
%    $Date: 2013/01/22 20:59:09 $
%    $Revision: 1.4.2.1 $
%
% Copyright © 2011 The General Hospital Corporation (Boston, MA) "MGH"
%
% Terms and conditions for use, reproduction, distribution and contribution
% are found in the 'FreeSurfer Software License Agreement' contained
% in the file 'LICENSE' found in the FreeSurfer distribution, and here:
%
% https://surfer.nmr.mgh.harvard.edu/fswiki/FreeSurferSoftwareLicense
%
% Reporting: freesurfer@nmr.mgh.harvard.edu
%


%fid = fopen(fname, 'r') ;
%nvertices = fscanf(fid, '%d', 1);
%all = fscanf(fid, '%d %f %f %f %f\n', [5, nvertices]) ;
%curv = all(5, :)' ;

% open it as a big-endian file


%QUAD_FILE_MAGIC_NUMBER =  (-1 & 0x00ffffff) ;
%NEW_QUAD_FILE_MAGIC_NUMBER =  (-3 & 0x00ffffff) ;

TRIANGLE_FILE_MAGIC_NUMBER =  16777214 ;
QUAD_FILE_MAGIC_NUMBER =  16777215 ;

fid = fopen(fname, 'rb', 'b') ;
if (fid < 0)
    str = sprintf('could not open curvature file %s.', fname) ;
    error(str) ;
end
magic = fread3(fid) ;

if(magic == QUAD_FILE_MAGIC_NUMBER)
    vnum = fread3(fid) ;
    fnum = fread3(fid) ;
    vertex_coords = fread(fid, vnum*3, 'int16') ./ 100 ;
    if (nargout > 1)
        for i=1:fnum
            for n=1:4
                faces(i,n) = fread3(fid) ;
            end
        end
    end
elseif (magic == TRIANGLE_FILE_MAGIC_NUMBER)
    fgets(fid) ;
    fgets(fid) ;
    vnum = fread(fid, 1, 'int32') ;
    fnum = fread(fid, 1, 'int32') ;
    vertex_coords = fread(fid, vnum*3, 'float32') ;
    if (nargout > 1)
        faces = fread(fid, fnum*3, 'int32') ;
        faces = reshape(faces, 3, fnum)' ;
    end
end

vertex_coords = reshape(vertex_coords, 3, vnum)' ;
fclose(fid) ;
return;

function varargout = Check_Points_Inside_Surface(varargin)
%
% Syntax :
% inVec = Check_Points_Inside_Surface(Surf,pCoords);
%
% This function tests if points are inside a 3D triangulated (faces/vertices) surface
%
% Input Parameters:
%   Surf        : Surfaces files.
%   pCoords     : Points coordinates
%
% Output Parameters:
%   inVec       : Boolean vector containing 1s for points inside the
%                 surface and 0 otherwise.
%
% Related references:
%
%
% See also: 
%__________________________________________________
% Authors: Yasser Aleman Gomez
% Neuroimaging Department
% Cuban Neuroscience Center
% November 30th 2006
% Version $1.0
Surf = varargin{1};
pCoords = varargin{2};
epsilon = 10^-5;
%% =============== End of Checking input parameters ===================== %

%% ======================== Main Program  =============================== %
% Surface vertices and faces
VertP  = Surf.SurfData.vertices;
FacesP = Surf.SurfData.faces;
np = cross(VertP(FacesP(:,1),:)-VertP(FacesP(:,2),:),VertP(FacesP(:,3),:)-VertP(FacesP(:,2),:),2); Dp = -1*dot(np,VertP(FacesP(:,1),:),2);

% Random Direction
rDirec = rand(1,3);rDirec = rDirec./sqrt(rDirec*rDirec');
% rDirec = [0 0 1]*eps;
rDirec = repmat(rDirec,[size(pCoords,1) 1]);

% Creating line coordinates
P1 = pCoords; P2 = pCoords-rDirec;
Npoints = size(P1,1);

inVec = zeros(size(pCoords,1),1);
for po =1:Npoints
    Num = dot(np,repmat(P1(po,:),[size(np,1) 1]),2)+Dp; Den = dot(np,repmat(P2(po,:)-P1(po,:),[size(np,1) 1]),2); % Creating Lines
    
    
    t = -1*Num./Den;clear Num Den; % Lines parameters
    xint = single(repmat(P1(po,1)',[size(FacesP,1) 1])+t.*(repmat((P2(po,1)-P1(po,1))',[size(FacesP,1) 1]))); % Line parametrization
    yint = single(repmat(P1(po,2)',[size(FacesP,1) 1])+t.*(repmat((P2(po,2)-P1(po,2))',[size(FacesP,1) 1])));
    zint = single(repmat(P1(po,3)',[size(FacesP,1) 1])+t.*(repmat((P2(po,3)-P1(po,3))',[size(FacesP,1) 1])));clear t;
    
   
    
    
    v0 = VertP(FacesP(:,3),:) - VertP(FacesP(:,1),:);
    v1 = VertP(FacesP(:,2),:) - VertP(FacesP(:,1),:);
    v2 = [xint yint zint]- VertP(FacesP(:,1),:);
       
    
    % dot products
    dot00 = dot(v0, v0, 2);
    dot01 = dot(v0, v1, 2);
    dot02 = dot(v0, v2, 2);
    dot11 = dot(v1, v1, 2);
    dot12 = dot(v1, v2, 2);
    
    % barycentric coordinates
    invDenom = 1 ./ (dot00 .* dot11 - dot01 .* dot01);
    u = (dot11 .* dot02 - dot01 .* dot12) .* invDenom;
    v = (dot00 .* dot12 - dot01 .* dot02) .* invDenom;
    out = u >= -epsilon & v >= -epsilon & (u+v-epsilon) <= 1; 
    ind = find(out); 
    
    
    

    
    
%     angP2p3 = (acos(dot(PpP2,PpP3,2)./(normm(PpP2).*normm(PpP3))))*180/pi; % Angles between each face point and the interception point inpial surface
%     angP1p3 = (acos(dot(PpP1,PpP3,2)./(normm(PpP1).*normm(PpP3))))*180/pi;
%     angP1p2 = (acos(dot(PpP1,PpP2,2)./(normm(PpP1).*normm(PpP2))))*180/pi;
%     
%     ind = find(round(angP2p3+angP1p3+angP1p2) == 360);
    [inte,indord] = unique([xint(ind) yint(ind) zint(ind)],'rows');ind = ind(indord); % Line interception with pial surface
    
    if ~isempty(inte)
        orientsign = sign((dot(inte -repmat(pCoords(po,:),[size(inte,1) 1]),repmat(rDirec(po,:),[size(inte,1) 1]),2))); % Detecting Orientation
        ind = find(orientsign >0);
        if mod(length(ind),2)
            inVec(po,1) = 1;
        end
    end
end
%% ================== End of Main Program  ============================== %
% Outputs
varargout{1} = inVec;
return;

function N=patchnormals(FV)
% This function PATCHNORMALS calculates the normals of a triangulated
% mesh. PATCHNORMALS calls the patchnormal_double.c mex function which 
% first calculates the normals of all faces, and after that calculates 
% the vertice normals from the face normals weighted by the angles 
% of the faces.
%
% N=patchnormals(FV);
%
% Inputs,
%   FV : A struct containing FV.faces with a facelist Nx3 and FV.vertices
%        with a Nx3 vertices list. Such a structure is created by Matlab
%        Patch function
% Outputs,
%   N : A Mx3 list with the normals of all vertices
%
% Example,
%   % Compile the c-coded function
%   mex patchnormals_double.c -v
%
%   % Load a triangulated mesh of a sphere
%   load sphere; 
%
%   % Calculate the normals
%   N=patchnormals(FV);
%
%   % Show the normals
%   figure, patch(FV,'FaceColor',[1 0 0]); axis square; hold on;
%   for i=1:size(N,1);
%       p1=FV.vertices(i,:); p2=FV.vertices(i,:)+10*N(i,:);       
%       plot3([p1(1) p2(1)],[p1(2) p2(2)],[p1(3) p2(3)],'g-');
%   end       
%
% Function is written by D.Kroon University of Twente (June 2009)


sizev=size(FV.vertices);
% Check size of vertice array
if((sizev(2)~=3)||(length(sizev)~=2))
    error('patchnormals:inputs','The vertice list is not a m x 3 array')
end

sizef=size(FV.faces);
% Check size of vertice array
if((sizef(2)~=3)||(length(sizef)~=2))
    error('patchnormals:inputs','The vertice list is not a m x 3 array')
end

% Check if vertice indices exist
if(max(FV.faces(:))>size(FV.vertices,1))
    error('patchnormals:inputs','The face list contains an undefined vertex index')
end

% Check if vertice indices exist
if(min(FV.faces(:))<1)
    error('patchnormals:inputs','The face list contains an vertex index smaller then 1')
end

[Nx,Ny,Nz]=patchnormals_double(double(FV.faces(:,1)),double(FV.faces(:,2)),double(FV.faces(:,3)),double(FV.vertices(:,1)),double(FV.vertices(:,2)),double(FV.vertices(:,3)));

N=zeros(length(Nx),3);
N(:,1)=Nx;
N(:,2)=Ny;
N(:,3)=Nz;
return;
function [retval] = fread3(fid)
% [retval] = fd3(fid)
% read a 3 byte integer out of a file


%
% fread3.m
%
% Original Author: Bruce Fischl
% CVS Revision Info:
%    $Author: nicks $
%    $Date: 2011/03/02 00:04:12 $
%    $Revision: 1.3 $
%
% Copyright © 2011 The General Hospital Corporation (Boston, MA) "MGH"
%
% Terms and conditions for use, reproduction, distribution and contribution
% are found in the 'FreeSurfer Software License Agreement' contained
% in the file 'LICENSE' found in the FreeSurfer distribution, and here:
%
% https://surfer.nmr.mgh.harvard.edu/fswiki/FreeSurferSoftwareLicense
%
% Reporting: freesurfer@nmr.mgh.harvard.edu
%

b1 = fread(fid, 1, 'uchar') ;
b2 = fread(fid, 1, 'uchar') ;
b3 = fread(fid, 1, 'uchar') ;
retval = bitshift(b1, 16) + bitshift(b2,8) + b3 ;
