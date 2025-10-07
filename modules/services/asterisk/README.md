This file serves as some sort of notebook until I'll write a proper article on bl0v3.com's blog on setting up and using asterisk and callfiles and bla bla. Thus


In order to run asterisk we need to create 2 configuration files. One is called `pjsip.conf` and the other one is called `extensions.conf`. Thus our NixOS configuration looks something like this:

```nix
{
    services.asterisk = {
        enable = true;
        confFiles = {
            "pjsip.conf" =  import ./pjsip_config.nix;
            "extensions.conf" =  import ./extensions_config.nix;
        };
    };
}
```

Note that the `import` expression as seen above calls the nix file specified by the
path __thats relative to the file containing the import__ has to return a string for
the setup shown above.

## TODO specifically link/explain my setup as well instead of providing a generalized form


### TODO ... explain pjsip

If you have one of these cheap ISP provided "speedport" routers  __(I believe  its a speedport 4 in my case)__, going to the `ip pbx`TODO  section should reveal something like

# TODO link $CWD/speedport_creds.png

Thus we want our `pjsip.conf` config file to contain the following sections:
# TODO V mention the templates we used elsewhere in our configs 

```
; --- Authentication ---
[speedport-auth]
type = auth
auth_type = userpass
username = nutzer-1@speedport.ip    ; auth_name from router
password = -AY$pAx2QB1Tvq           ; auth_pass from router
```

As of the way NixOS works all secrets you import/source delcaratively from within any .nix file would be copied into the nix store under `/nix/store/<hash>-pkgsname` being world readable (__as in readable for every user on your system__). To to avoid this you could either:

- use the `#include <path>` directive pjsips config parser provides. So replacing

```
username = nutzer-1@speedport.ip    ; auth_name from router
password = -AY$pAx2QB1Tvq           ; auth_pass from router
```

with

```
#include "pjsip_passwords.conf"
```

lets say ... and then putting

```
username = nutzer-1@speedport.ip    ; auth_name from router
password = -AY$pAx2QB1Tvq           ; auth_pass from router
```

inside of `pjsip_passwords.conf`. This would make asterisk read in the file at whatever path you specified at runtime and get around the issue of it going into the Nix store. But if you want a fully declarative setup like me this isn't an option thus:

- you could also use sops.nix **TODO LINK IT** to provide the asterisk user/service with access to the secret which will be present somewhere in `/run/secrets/` during your services runtime but never actually make it into the nix store in an unencrypted fashion. I used sth like this:

```
{
    sops.secrets = {
        "speedport_sip_credentials/auth" = {
          neededForUsers = false;
          owner = "asterisk";
          restartUnits = [
            "asterisk.service"
          ];
        };
    };
}
```

and thus my authentication section looks more like this:

```
; --- Authentication ---
[${trunkName}-auth]
type = auth
auth_type = userpass
#include /run/secrets/speedport_sip_credentials/auth
```

essentially this just achieves the same as the import from above where whats contained within the imported file are our `username=` and `password=` definitions>


# TODO explain how we created the sops secret and so on

assuming `asterisk.service` is running you can (either as the asterisk user via `su -s /bin/sh asterisk` or as a root/priviledged user run

```
asterisk -rvvvvv
```

and should be dropped into a cli interface which looks sth like this:


```
[root@lahost:~]# asterisk -rvvvv
Asterisk 20.15.2, Copyright (C) 1999 - 2025, Sangoma Technologies Corporation and others.
Created by Mark Spencer <markster@digium.com>
Asterisk comes with ABSOLUTELY NO WARRANTY; type 'core show warranty' for details.
This is free software, with components licensed under the GNU General Public
License version 2 and other licenses; you are welcome to redistribute it under
certain conditions. Type 'core show license' for details.
=========================================================================
Connected to Asterisk 20.15.2 currently running on raspi4-home (pid = 28513)
lahost*CLI> pjsip show auth speedport-auth
```

typing `pjsip show auths` should reveal one (or possibly multiple if desired) "auth" sections just like we created above. This looks something like:


```
  I/OAuth:  <AuthId/UserName.............................................................>
==========================================================================================

     Auth:  speedport-auth/nutzer-1@speedport.ip

Objects found: 1
```

To confirm if an "auth" object is properly setup you can use `pjsip show auth <authname from above>` thus in my case running `pjsip show auth speedport-auth` reveals:

```
  I/OAuth:  <AuthId/UserName.............................................................>
==========================================================================================

     Auth:  speedport-auth/nutzer-1@speedport.ip

 ParameterName            : ParameterValue
 ================================================
 auth_type                : userpass
 md5_cred                 : 
 nonce_lifetime           : 32
 oauth_clientid           : 
 oauth_secret             : 
 password                 : -AY$pAx2QB1Tvq
 password_digest          : 
 realm                    : 
 refresh_token            : 
 supported_algorithms_uac : MD5
 supported_algorithms_uas : MD5
 username                 : nutzer-1@speedport.ip
```

(yes I'm aware that pic related displays one of the passwords i generated lol)

# TODO explain 
- type = registration `pjsip show registration reg-speedport`
```
 <Registration/ServerURI..............................>  <Auth....................>  <Status.
......>
==========================================================================================

 reg-speedport/sip:speedport.ip                          speedport-auth              Register
ed        (exp. 80s)

 ParameterName            : ParameterValue
 ================================================
 auth_rejection_permanent : true
 client_uri               : sip:**71@speedport.ip
 contact_header_params    : 
 contact_user             : 
 endpoint                 : 
 expiration               : 3600
 fatal_retry_interval     : 0
 forbidden_retry_interval : 300
 line                     : false
 max_random_initial_delay : 10
 max_retries              : 10
 outbound_auth            : speedport-auth
 outbound_proxy           : 
 retry_interval           : 60
 security_negotiation     : no
 server_uri               : sip:speedport.ip
 support_outbound         : no
 support_path             : false
 transport                : transport-udp

```
- type = endpoint (no need to show the config)

- type = aor `pjsip show aor speedport-aor`
```
      Aor:  <Aor..............................................>  <MaxContact>
    Contact:  <Aor/ContactUri............................> <Hash....> <Status> <RTT(ms)..>
==========================================================================================

      Aor:  speedport-aor                                        1
    Contact:  speedport-aor/sip:speedport.ip               3d86f74968 NonQual         nan


 ParameterName        : ParameterValue
 =======================================
 authenticate_qualify : false
 contact              : sip:speedport.ip
 default_expiration   : 3600
 mailboxes            : 
 max_contacts         : 1
 maximum_expiration   : 7200
 minimum_expiration   : 60
 outbound_proxy       : 
 qualify_2xx_only     : false
 qualify_frequency    : 0
 qualify_timeout      : 3.000000
 remove_existing      : false
 remove_unavailable   : false
 support_path         : false
 voicemail_extension  : 
```

NOTE: The NixOS module behaves (in my eyes) "broken" in the sense that running nixos-rebuild will not cause asterisk.service to be restarted. Thus you'd need to run `systemctl restart asterisk.service` (or: **TODO explain how to restart it from within asterisk**). Save yourself the time I lost by restarting asterisk whenever you expect a certain configuration value to be present BUT its not !!!


TODO explain 
```
      "extensions.conf" = builtins.readFile ./extensions.conf;
```

mentioning 

`INC(`s misleading nature, `${MATH(.... , formatter )}`  callfiles, spool dir permissions. Extensions.

and `logger add channel console notice,warning,error,verbose,dtmf` (as there is no console channel by default if you use `services.asterisk`
AND ** THE FACT THAT CALLFILES HAVE TO BE MV'd install or cp doesnot WORK RACE CONDITION BLA BLA**
