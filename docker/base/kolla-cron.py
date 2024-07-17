#!/usr/bin/env python

import sys
import subprocess
from urllib.parse import urlparse, parse_qs
from redis.sentinel import Sentinel
import configparser
import argparse
import logging
from datetime import datetime

def setup_logging(log_file):
    logging.basicConfig(
        filename=log_file,
        level=logging.INFO,
        format='%(asctime)s.%(msecs)03d %(message)s',
        datefmt='%Y-%m-%d %H:%M:%S',
    )

def parse_backend_url(backend_url):
    url = urlparse(backend_url)
    username = url.username
    password = url.password
    sentinels = [(url.hostname, url.port)]
    query_params = parse_qs(url.query)

    if 'sentinel_fallback' in query_params:
        for fallback in query_params['sentinel_fallback']:
            host, port = fallback.split(':')
            sentinels.append((host, int(port)))

    master_name = query_params.get('sentinel', ['mymaster'])[0]
    db = int(query_params.get('db', [0])[0])
    socket_timeout = int(query_params.get('socket_timeout', [0])[0])
    retry_on_timeout = query_params.get('retry_on_timeout', ['no'])[0].lower() == 'yes'

    return {
        'username': username,
        'password': password,
        'sentinels': sentinels,
        'master_name': master_name,
        'db': db,
        'socket_timeout': socket_timeout,
        'retry_on_timeout': retry_on_timeout
    }

def acquire_lock(sentinel, lock_name, ttl, password=None):
    try:
        master = sentinel.master_for(config['master_name'], socket_timeout=config['socket_timeout'], password=password)
        lock_acquired = master.set(lock_name, "locked", nx=True, ex=ttl)
        return lock_acquired
    except Exception as e:
        logging.error(f"Failed to acquire lock: {e}")
        return False

def release_lock(sentinel, lock_name, password=None):
    try:
        master = sentinel.master_for(config['master_name'], socket_timeout=config['socket_timeout'], password=password)
        master.delete(lock_name)
    except Exception as e:
        logging.error(f"Failed to release lock: {e}")

def run_cron_job(sentinel, lock_name, ttl, script, password=None):
    lock_acquired = acquire_lock(sentinel, lock_name, ttl, password)
    if lock_acquired:
        logging.info("Lock acquired. Running the script.")
        try:
            result = subprocess.run(script, shell=True, check=True, stdout=subprocess.PIPE, stderr=subprocess.PIPE)
            stdout_lines = result.stdout.decode().strip().split('\n')
            stderr_lines = result.stderr.decode().strip().split('\n')

            for line in stdout_lines:
                if line:
                    logging.info(line)
            for line in stderr_lines:
                if line:
                    logging.error(line)
        except subprocess.CalledProcessError as e:
            logging.error(f"Script failed with error: {e}")
        finally:
            release_lock(sentinel, lock_name, password)
            logging.info("Lock released.")
    else:
        logging.info("Lock not acquired. Another instance is running.")

def load_config(config_path):
    config = configparser.ConfigParser()
    config.read(config_path)
    return config

if __name__ == "__main__":
    parser = argparse.ArgumentParser(description='Run a cron job with a Redis lock.')
    parser.add_argument('--script', required=True, help='The script to be executed.')
    parser.add_argument('--config', default='/etc/kolla-cron/cron.ini', help='Path to the config file.')
    parser.add_argument('--lock-name', required=True, help='The name of the lock to be used.')
    parser.add_argument('--log-file', default='/var/log/kolla/nova/nova-db-manager.log', help='Path to the log file.')
    args = parser.parse_args()

    script = args.script
    config_path = args.config
    lock_name = args.lock_name
    log_file = args.log_file

    setup_logging(log_file)

    config = load_config(config_path)
    backend_url = config['redis']['backend_url']
    config = parse_backend_url(backend_url)

    ttl = 600  # Time to live for the lock in seconds

    sentinel = Sentinel(config['sentinels'], socket_timeout=config['socket_timeout'], password=config['password'])

    # Debugging: Print the available masters
    try:
        masters = sentinel.discover_master(config['master_name'])
        logging.info(f"Discovered master: {masters}")
    except Exception as e:
        logging.error(f"Error discovering master: {e}")

    run_cron_job(sentinel, lock_name, ttl, script, config['password'])
