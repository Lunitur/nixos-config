{ ... }:
{
  flake.nixosModules.jupyter-carjin =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      python-datascience = pkgs.python3.withPackages (ps: [
        ps.ipykernel
        ps.pandas
        ps.numpy
        ps.matplotlib
        ps.scikit-learn
      ]);
    in
    {
      services.jupyter = {
        enable = true;
        password = "argon2:$argon2id$v=19$m=10240,t=10,p=8$Dm5ldc9Rm8wEb+QJuu8zJw$eqsaxSaVaVQw79sN4wlzdPPNTtrQvu57uES1M4GtEaw";
        user = "carjin";
        group = "users";
        command = "jupyter lab";
        kernels = {
          clojure = pkgs.clojupyter.definition;
          octave = pkgs.octave-kernel.definition;
          python-datascience = {
            displayName = "Python (Data Science)";
            argv = [
              "${python-datascience.interpreter}"
              "-m"
              "ipykernel_launcher"
              "-f"
              "{connection_file}"
            ];
            language = "python";
            logo32 = "${python-datascience}/${python-datascience.sitePackages}/ipykernel/resources/logo-32x32.png";
            logo64 = "${python-datascience}/${python-datascience.sitePackages}/ipykernel/resources/logo-64x64.png";
          };
        };
      };
      environment.systemPackages = [ pkgs.jupyter-all ];
    };
}
