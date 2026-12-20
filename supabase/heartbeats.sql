-- 【経緯】この方式は機能しなかった。テーブルは作成済みだが現在は使っていない。
--
-- Supabase の無料プロジェクト自動休止を防ぐため、日次で1行INSERTしていた。
-- しかし最終測定の10日後に休止した（その前に試した日次GETでは8日後）。
-- 公式の文言は "low activity in a 7-day period" で、1日1行の書き込みは定義上
-- 「低活動」にあたるため、安価な keepalive では原理的に防げないと結論した。
-- 詳細は .github/workflows/keepalive.yml のコメントを参照。
--
-- テーブル自体は無害なので残してある。再作成が必要になった場合に備えて記録。

create table if not exists public.heartbeats (
  id     uuid primary key default gen_random_uuid(),
  at     timestamptz not null default now(),
  source text
);

create index if not exists heartbeats_at_idx on public.heartbeats (at desc);

alter table public.heartbeats enable row level security;

-- records と同じ方針。anon は INSERT のみ。読み取り・更新・削除は不可
drop policy if exists "anon insert only" on public.heartbeats;
create policy "anon insert only" on public.heartbeats
  for insert to anon with check (true);

-- プロジェクト設定で「新規テーブルの自動公開」をオフにしているため明示的に付与する
grant insert on public.heartbeats to anon;


-- 動作確認（ダッシュボードからは自分の権限で読めます）
-- select count(*) as 件数, max(at) as 最終 from public.heartbeats;

-- 古い行の掃除が必要になったら（年365行程度なので当面不要）
-- delete from public.heartbeats where at < now() - interval '90 days';
