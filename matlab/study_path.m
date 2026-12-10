function path = study_path(relative)
% Resolve a path below the private, writable historical study tree.
root = getenv('STRESS_MEMORY_ROOT');
if isempty(root) || ~isfolder(root)
    error('Set STRESS_MEMORY_ROOT to an existing private study directory.');
end
relative = char(relative);
if isempty(relative)
    path = root;
    return
end
path = fullfile(root, strrep(relative, '/', filesep));
% Some historical scripts append a filename directly to a directory string.
if endsWith(relative, '/') && ~endsWith(path, filesep)
    path = [path, filesep];
end
end
