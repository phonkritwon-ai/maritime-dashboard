-- ================================================
-- Maritime Intelligence Dashboard — Supabase Schema
-- รันใน Supabase Dashboard > SQL Editor
-- ================================================

-- 1. VESSELS TABLE
create table if not exists public.vessels (
  id          serial primary key,
  vessel_id   text not null unique,
  name        text not null,
  flag        text,
  type        text,
  speed_kn    numeric(5,1),
  heading     integer,
  lat         numeric(8,5),
  lon         numeric(8,5),
  risk_level  text check (risk_level in ('CRITICAL','MEDIUM','LOW','HIGH')),
  status      text check (status in ('ALERT','MONITORED','NORMAL')),
  updated_at  timestamptz default now()
);

-- 2. INTEL ITEMS TABLE
create table if not exists public.intel_items (
  id            serial primary key,
  level         text not null check (level in ('critical','high','medium','low')),
  time_ict      text not null,
  title         text not null,
  location_name text,
  coordinates   text,
  body          text,
  action        text,
  tags          text[],
  created_at    timestamptz default now()
);

-- 3. ALERTS TABLE
create table if not exists public.alerts (
  id         serial primary key,
  level      text not null check (level in ('critical','high','medium','low')),
  time_ict   text not null,
  title      text not null,
  body       text,
  action     text,
  created_at timestamptz default now()
);

-- ================================================
-- SEED DATA
-- ================================================

insert into public.vessels (vessel_id, name, flag, type, speed_kn, heading, lat, lon, risk_level, status) values
  ('V001', 'MV PACIFIC SPIRIT',  'TH', 'Container',    14.2, 45,  6.80000, 101.20000, 'LOW',      'MONITORED'),
  ('V002', 'UNKNOWN-7842',       NULL, 'Unknown',       12.0, 335, 6.20000, 102.70000, 'CRITICAL', 'ALERT'),
  ('V003', 'MV STELLAR JADE',    'SG', 'Tanker',        11.5, 180, 1.20000, 103.80000, 'LOW',      'NORMAL'),
  ('V004', 'MING HUA 7',         'CN', 'Cargo',          9.8, 270,15.10000, 117.40000, 'MEDIUM',   'MONITORED'),
  ('V005', 'MV ANDAMAN WAVE',    'MY', 'Bulk carrier',  13.1, 90,  5.40000, 100.30000, 'LOW',      'NORMAL')
on conflict (vessel_id) do nothing;

insert into public.intel_items (level, time_ict, title, location_name, coordinates, body, action, tags) values
  ('critical','08:42 ICT',
   '3 เรือไม่ทราบสัญชาติแล่นเข้าน้ำนอกน้ำไทยบริเวณช่องแคบมะละกา',
   'South China Sea','6°12''N 102°44''E',
   'พบเรือ 3 ลำปิด AIS สัญญาณเคลื่อนที่เข้าใกล้เขตแดนทางทะเล บริเวณ 6°N, 102°E ความเร็ว 12 นอต ทิศทาง NNW ตรวจพบโดยระบบ AIS Monitoring เมื่อเวลา 08:00 น. ระยะห่างจากเส้นประมาณ 4 ไมล์ทะเล',
   'พฤติกรรมสอดคล้องกับรูปแบบของการลักลอบขนส่งหรือการลาดตระเวนโดยไม่ได้รับอนุญาต แนะนำส่งหน่วยเฝ้าระวังตรวจสอบ',
   ARRAY['AIS-dark','Unknown vessel','Intrusion']),
  ('high','07:15 ICT',
   'รายงานการปฏิบัติการขุดเจาะน้ำมันผิดกฎหมายในอ่าวไทยตอนใต้',
   'Gulf of Thailand','7°30''N 101°22''E',
   'ดาวเทียม Sentinel-1 ตรวจพบโครงสร้างลอยน้ำขนาดใหญ่ที่ไม่มีในฐานข้อมูล ห่างจากชายฝั่ง 180 กม. บริเวณอ่าวไทยตอนใต้ โครงสร้างมีขนาดประมาณ 60×40 เมตร',
   'โครงสร้างดังกล่าวคาดว่าเป็น Jackup rig ขนาดกลาง ไม่มีการลงทะเบียนกับ PTTEP หรือหน่วยงานที่เกี่ยวข้อง',
   ARRAY['Illegal drilling','SAR detection','Unregistered']),
  ('high','06:30 ICT',
   'เรือบรรทุกสินค้าต้องสงสัยจากเมียนมาเข้าเทียบท่าโดยไม่แจ้ง',
   'Andaman Sea','9°58''N 98°38''E',
   'MV Unknown ทะเบียน Belize ขนาด 2,400 DWT เข้าท่าเรือย่อยในจังหวัดระนอง ไม่มีการแจ้งล่วงหน้าตาม FAL Convention ท่าเรือดังกล่าวไม่ใช่จุดเข้าออกที่ได้รับอนุญาต',
   'ประวัติเรือส่านี้เคยถูกพบในเส้นทางที่เกี่ยวกับการขนส่งสินค้าต้องห้ามในปี 2023 ควรตรวจสอบสินค้าโดยด่วน',
   ARRAY['Suspicious cargo','No-notice arrival','Belize flag']),
  ('medium','05:00 ICT',
   'กองทัพเรือจีนซ้อมรบบริเวณเส้นตอนสการิโบริ วันที่สอง',
   'South China Sea','15°07''N 117°44''E',
   'กองทัพเรือจีน (PLAN) ดำเนินการซ้อมรบต่อเนื่องเป็นวันที่สองในบริเวณ Scarborough Shoal มีเรือรบ 4 ลำและเรือดำน้ำ 1 ลำ ไม่มีการแจ้งเตือนการเดินเรือในพื้นที่',
   'ติดตามสถานการณ์อย่างใกล้ชิด รายงานต่อกองบัญชาการ Indo-Pacific ทุก 2 ชั่วโมง',
   ARRAY['PLAN exercise','Scarborough Shoal','SCS tension']),
  ('low','04:00 ICT',
   'ปรับปรุงรายงานสภาพอากาศ: คลื่นสูง 2-3 เมตร บริเวณช่องแคบ',
   'Strait of Malacca','5°20''N 100°18''E',
   'BMKG รายงานสภาพอากาศไม่เอื้ออำนวยในช่องแคบมะละกา คลื่นสูง 2-3 เมตร ลมแรง 15-20 นอต คาดว่าจะดีขึ้นภายใน 6 ชั่วโมง',
   'แจ้งเตือนเรือในพื้นที่ให้ระมัดระวัง พิจารณาเส้นทางสำรอง',
   ARRAY['Weather','Malacca Strait','Navigation advisory']);

insert into public.alerts (level, time_ict, title, body, action) values
  ('critical','08:42 ICT',
   '3 เรือไม่ทราบสัญชาติแล่นเข้าน้ำนอกน้ำไทยบริเวณช่องแคบมะละกา',
   'พบเรือ 3 ลำปิด AIS สัญญาณเคลื่อนที่เข้าใกล้เขตแดนทางทะเล บริเวณ 6°N, 102°E ความเร็ว 12 นอต ทิศทาง NNW',
   'พฤติกรรมสอดคล้องกับรูปแบบของการลักลอบขนส่งหรือการลาดตระเวนโดยไม่ได้รับอนุญาต แนะนำส่งหน่วยเฝ้าระวังตรวจสอบ'),
  ('high','07:15 ICT',
   'รายงานการปฏิบัติการขุดเจาะน้ำมันผิดกฎหมายในอ่าวไทยตอนใต้',
   'ดาวเทียม Sentinel-1 ตรวจพบโครงสร้างลอยน้ำขนาดใหญ่ที่ไม่มีในฐานข้อมูล ห่างจากชายฝั่ง 180 กม.',
   'โครงสร้างดังกล่าวคาดว่าเป็น Jackup rig ขนาดกลาง ไม่มีการลงทะเบียนกับ PTTEP หรือหน่วยงานที่เกี่ยวข้อง'),
  ('high','06:30 ICT',
   'เรือบรรทุกสินค้าต้องสงสัยจากเมียนมาเข้าเทียบท่าโดยไม่แจ้ง',
   'MV Unknown ทะเบียน Belize ขนาด 2,400 DWT เข้าท่าเรือย่อยในจังหวัดระนอง ไม่มีการแจ้งล่วงหน้าตาม FAL Convention',
   'ประวัติเรือส่านี้เคยถูกพบในเส้นทางที่เกี่ยวกับการขนส่งสินค้าต้องห้ามในปี 2023 ควรตรวจสอบสินค้าโดยด่วน');

-- ================================================
-- Enable Row Level Security (public read)
-- ================================================
alter table public.vessels    enable row level security;
alter table public.intel_items enable row level security;
alter table public.alerts      enable row level security;

create policy "Public read vessels"     on public.vessels     for select using (true);
create policy "Public read intel_items" on public.intel_items for select using (true);
create policy "Public read alerts"      on public.alerts      for select using (true);
