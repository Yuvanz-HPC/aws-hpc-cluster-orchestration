
#!/usr/bin/env bash

set -euo pipefail

NODE=$(hostname -s)

echo "Configuring local Slurm node: $NODE"

sudo systemctl enable --now munge

sudo install -d -o slurm -g slurm \
    /var/spool/slurmctld \
    /var/log/slurm

sudo install -d -o root -g root \
    /var/spool/slurmd

if sudo test -f /etc/slurm/slurm.conf; then
    sudo cp -a /etc/slurm/slurm.conf \
        "/etc/slurm/slurm.conf.bak.$(date +%s)"
fi

sudo tee /etc/slurm/slurm.conf > /dev/null <<EOF
ClusterName=local-hpc
SlurmctldHost=$NODE(127.0.0.1)

SlurmUser=slurm
AuthType=auth/munge

SlurmctldPort=6817
SlurmdPort=6818

StateSaveLocation=/var/spool/slurmctld
SlurmdSpoolDir=/var/spool/slurmd

SlurmctldLogFile=/var/log/slurm/slurmctld.log
SlurmdLogFile=/var/log/slurm/slurmd.log

SchedulerType=sched/backfill
SelectType=select/cons_tres
SelectTypeParameters=CR_CPU

ProctrackType=proctrack/linuxproc
TaskPlugin=task/none
ReturnToService=2

NodeName=$NODE NodeAddr=127.0.0.1 CPUs=4 Boards=1 SocketsPerBoard=1 CoresPerSocket=2 ThreadsPerCore=2 RealMemory=3500 State=UNKNOWN

PartitionName=compute Nodes=$NODE Default=YES MaxTime=01:00:00 State=UP
EOF

sudo systemctl enable slurmctld slurmd
sudo systemctl restart slurmctld
sudo systemctl restart slurmd

sleep 5

echo "Checking Slurm services..."
systemctl is-active slurmctld
systemctl is-active slurmd

echo "Checking cluster status..."
sinfo
scontrol show nodes

echo "Local Slurm configuration completed."
