# Created by `pipx`
set PATH $PATH $HOME/.local/bin

# Android SDK Paths
set -gx ANDROID_HOME /opt/android-sdk
set -gx ANDROID_SDK_ROOT /opt/android-sdk
set -gx PATH $ANDROID_HOME/platform-tools $PATH
set -gx PATH $ANDROID_HOME/tools $PATH
set -gx PATH $ANDROID_HOME/build-tools/35.0.0 $PATH

# Java SDK (system default stays 21)
set -gx JAVA_HOME /usr/lib/jvm/java-21-openjdk

# SSH Auth Socket
set -gx SSH_AUTH_SOCK /run/user/(id -u)/keyring/ssh

# Hadoop
set -gx HADOOP_HOME /usr
set -gx HADOOP_CONF_DIR /etc/hadoop
set -gx HADOOP_LOG_DIR ~/hadoop_logs
set -gx HADOOP_PID_DIR ~/hadoop_pids

alias start-hadoop 'start-dfs.sh && start-yarn.sh'
alias stop-hadoop 'stop-yarn.sh && stop-dfs.sh'
