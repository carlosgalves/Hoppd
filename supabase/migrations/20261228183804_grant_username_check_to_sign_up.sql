-- sign_up checks a username with the service role.

grant execute on function public.username_is_free(text) to service_role;
