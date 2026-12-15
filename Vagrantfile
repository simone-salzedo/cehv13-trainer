# CEHv13 lab con VM COMPLETE (VirtualBox + Vagrant) — alternativa realistica al Docker lab.
# Usala quando ti serve un OS reale (System Hacking locale, sniffing MITM realistico, scanning di un host vero).
#   Requisiti: VirtualBox + Vagrant installati.
#   Avvio:    vagrant up
#   Attacco:  vagrant ssh attacker
#   Spegni:   vagrant halt     (distruggi: vagrant destroy -f)
#
# Rete privata ISOLATA 10.10.10.0/24 (host-only): attacca SOLO queste VM.
# Per l'Active Directory (AS-REP, Kerberoast, spraying) usa GOAD, gia' basato su Vagrant:
#   https://github.com/Orange-Cyberdefense/GOAD

Vagrant.configure("2") do |config|

  # Attaccante: Kali
  config.vm.define "attacker" do |a|
    a.vm.box = "kalilinux/rolling"
    a.vm.hostname = "attacker"
    a.vm.network "private_network", ip: "10.10.10.9"
    a.vm.provider "virtualbox" do |v|
      v.name = "ceh-attacker"
      v.memory = 4096
      v.cpus = 2
    end
  end

  # Target vulnerabile: Metasploitable3 (Ubuntu 14.04) — molti servizi sfruttabili
  config.vm.define "target" do |t|
    t.vm.box = "rapid7/metasploitable3-ub1404"
    t.vm.hostname = "target"
    t.vm.network "private_network", ip: "10.10.10.12"
    t.vm.provider "virtualbox" do |v|
      v.name = "ceh-target"
      v.memory = 2048
    end
  end

end
