# inception 📚

inception - 2022 (Common Core).

- Actual Status : validated (07/01/2022)

I updated the project since its validation.
The version is currently working on my own macbook without any VM.

## Configuration and data

Docker Desktop is required on macOS; Docker Engine with the Compose plugin works on Linux. Add the project domain to your local hosts file if you want to browse the site.

Create the local Compose configuration from the template before starting the stack:

```sh
cp srcs/.env.example srcs/.env
```

Replace every sample password in `srcs/.env` with a unique local value. The real
configuration is ignored by Git. Docker Compose stores MariaDB, WordPress files, and Nginx logs
in named volumes. `make config` validates the rendered Compose configuration. `make clean` stops and removes containers and the project
network while preserving those volumes; remove volumes explicitly with
`docker compose -f srcs/docker-compose.yml down -v` only when you intend to erase
all database and site data.

[Watch](https://youtu.be/wGJFx-H6KX8)

<img width="1433" alt="inception" src="https://github.com/malatinipro/inception/assets/77189438/fb84c467-d88d-478e-ae49-0f9d093adeaf">
<img width="1437" alt="comment" src="https://github.com/malatinipro/inception/assets/77189438/1d3ec130-cf06-4fd7-bb4f-e5f6936e7a20">
<img width="1439" alt="images" src="https://github.com/malatinipro/inception/assets/77189438/73f09200-2472-415c-96c3-8cd2fea726f5">

Thanks @raccoman for your great example repository.
![Alt text](/inception.png?raw=true 'Inception')
