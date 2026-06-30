import psycopg2
from faker import Faker
import random
from datetime import datetime, timedelta

fake = Faker()

# ---- CONNECTION SETTINGS: change password to yours ----
conn = psycopg2.connect(
    host="localhost",
    port="5432",
    database="healthcare_claims_project",
    user="postgres",
    password="your_password"
)
cur = conn.cursor()

NETWORK_STATUSES = ['IN_NETWORK', 'OUT_OF_NETWORK']
ELIGIBILITY_STATUSES = ['ACTIVE', 'INACTIVE', 'PENDING']
CLAIM_STATUSES = ['SUBMITTED', 'APPROVED', 'REJECTED', 'PENDING']
SPECIALTIES = ['Cardiology', 'Orthopedics', 'Pediatrics', 'Dermatology',
               'General Medicine', 'Neurology', 'Oncology', 'Psychiatry']
PLAN_TYPES = ['PPO', 'HMO', 'EPO', 'POS']

# ---------- 1. Insert Providers ----------
print("Inserting providers...")
provider_ids = []
for _ in range(200):
    name = fake.company() + " " + random.choice(["Clinic", "Hospital", "Medical Center"])
    specialty = random.choice(SPECIALTIES)
    npi = str(random.randint(1000000000, 9999999999))
    status = random.choice(NETWORK_STATUSES)
    cur.execute("""
        INSERT INTO providers (provider_name, specialty, npi_number, network_status)
        VALUES (%s, %s, %s, %s) RETURNING provider_id
    """, (name, specialty, npi, status))
    provider_ids.append(cur.fetchone()[0])

# ---------- 2. Insert Members ----------
print("Inserting members...")
member_ids = []
for _ in range(2000):
    name = fake.name()
    dob = fake.date_of_birth(minimum_age=1, maximum_age=90)
    gender = random.choice(['M', 'F'])
    plan = random.choice(PLAN_TYPES)
    elig = random.choices(ELIGIBILITY_STATUSES, weights=[80, 10, 10])[0]  # mostly active
    enroll_date = fake.date_between(start_date='-5y', end_date='today')
    cur.execute("""
        INSERT INTO members (member_name, date_of_birth, gender, plan_type, eligibility_status, enrollment_date)
        VALUES (%s, %s, %s, %s, %s, %s) RETURNING member_id
    """, (name, dob, gender, plan, elig, enroll_date))
    member_ids.append(cur.fetchone()[0])

# ---------- 3. Insert Claims (with some intentional bad data for data quality checks later) ----------
print("Inserting claims...")
claim_ids = []
for i in range(8000):
    member_id = random.choice(member_ids)
    provider_id = random.choice(provider_ids)
    claim_date = fake.date_between(start_date='-2y', end_date='today')
    amount = round(random.uniform(50, 15000), 2)
    status = random.choices(CLAIM_STATUSES, weights=[20, 50, 20, 10])[0]
    diag_code = "D" + str(random.randint(100, 999))
    proc_code = "P" + str(random.randint(1000, 9999))

    # Intentionally inject ~3% bad data for later data-quality analysis
    if random.random() < 0.03:
        amount = -50.00  # invalid negative amount
    if random.random() < 0.02:
        claim_date = datetime.now().date() + timedelta(days=30)  # future date (invalid)

    cur.execute("""
        INSERT INTO claims (member_id, provider_id, claim_date, claim_amount, claim_status, diagnosis_code, procedure_code)
        VALUES (%s, %s, %s, %s, %s, %s, %s) RETURNING claim_id
    """, (member_id, provider_id, claim_date, amount, status, diag_code, proc_code))
    claim_ids.append(cur.fetchone()[0])

# ---------- 4. Insert Claim Status History ----------
print("Inserting claim status history...")
for claim_id in random.sample(claim_ids, 3000):  # not every claim has history
    old_status = random.choice(CLAIM_STATUSES)
    new_status = random.choice(CLAIM_STATUSES)
    changed_by = fake.user_name()
    cur.execute("""
        INSERT INTO claim_status_history (claim_id, old_status, new_status, changed_by)
        VALUES (%s, %s, %s, %s)
    """, (claim_id, old_status, new_status, changed_by))

conn.commit()
cur.close()
conn.close()
print("Done! Data inserted successfully.")