function voxelize_into_open_printimage(stlPath, outMatPath)
% Reuse an already-open printimage GUI session.
%
% Example:
%   voxelize_into_open_printimage( ...
%       'C:\...\19.stl', ...
%       'C:\...\19_voxelized.mat')

    if ~isfile(stlPath)
        error('STL file not found: %s', stlPath);
    end

    % Find the already-open printimage window
    fig = findall(0, 'Type', 'figure', 'Name', 'printimage');
    if isempty(fig)
        % fallback: any GUIDE figure running printimage
        figs = findall(0, 'Type', 'figure');
        matched = [];
        for i = 1:numel(figs)
            f = figs(i);
            if isappdata(f, 'GUIDEOptions')
                matched = f;
                break;
            end
        end
        if isempty(matched)
            error('No open printimage GUI found. Open printimage first.');
        end
        fig = matched(1);
    else
        fig = fig(1);
    end

    handles = guidata(fig);
    if isempty(handles)
        error('Could not retrieve guidata handles from the open printimage window.');
    end

    global STL

    % Match the GUI load behavior
    set(handles.lockAspectRatio, 'Value', 1);
    set(fig, 'Name', stlPath);

    updateSTLfile(handles, stlPath);
    drawnow;

    % Force regeneration so stale voxel state is not reused
    STL.print.rescale_needed = true;
    STL.preview.rescale_needed = true;
    STL.print.voxelise_needed = true;
    STL.preview.voxelise_needed = true;
    STL.print.valid = 0;

    % Refresh preview like normal GUI flow
    update_3d_preview(handles);
    drawnow;
    printimage('voxelise_print_button_Callback', fig, [], handles);
    drawnow;

    % Sanity check
    if ~isfield(STL, 'print') || ~isfield(STL.print, 'valid') || ~STL.print.valid
        error('Voxelization failed or did not produce a valid state.');
    end

    if nargin >= 2 && ~isempty(outMatPath)
        save(outMatPath, 'STL', '-v7.3');
        fprintf('Saved voxelized state to:\n  %s\n', outMatPath);
    end
end