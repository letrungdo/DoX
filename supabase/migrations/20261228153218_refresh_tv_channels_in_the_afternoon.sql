-- The channel list is rebuilt at 17:00 ICT (10:00 UTC) instead of 03:00.
--
-- The run keeps what it finds playing, and three in the morning is the worst
-- time to look: hosts are being restarted and local stations have signed off
-- for the night. Late afternoon has everyone on the air, and the list is
-- fresh for the evening. Swapping it while people watch is safe, since
-- `replace_tv_channels` does it in one transaction. Still every other day.
select cron.alter_job(
  (select jobid from cron.job where jobname = 'refresh-tv-channels'),
  schedule := '0 10 */2 * *'
);
