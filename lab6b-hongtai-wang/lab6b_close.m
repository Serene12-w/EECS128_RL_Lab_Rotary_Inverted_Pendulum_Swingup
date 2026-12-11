function lab6b_close(mdl)
%LAB6B_CLOSE Discard the temporary, in-memory changes to the course models.
if bdIsLoaded(mdl)
    set_param(mdl,'FastRestart','off');
    close_system(mdl,0);
end
if bdIsLoaded('QuanserQube')
    close_system('QuanserQube',0);
end
end
