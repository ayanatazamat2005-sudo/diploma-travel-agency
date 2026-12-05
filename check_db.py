import sqlite3, os

if os.path.exists('diploma.db'):
    os.remove('diploma.db')

c = sqlite3.connect('diploma.db')
c.executescript(open('db/schema.sql', encoding='utf-8').read())
print('schema OK')

for t in ['roles', 'users', 'countries', 'visa_types', 'tours', 'client_preferences',
          'orders', 'document_types', 'visa_requirements', 'visa_applications',
          'application_documents', 'ai_messages', 'form_check_results']:
    print(t, c.execute(f'SELECT COUNT(*) FROM {t}').fetchone()[0])

queries = open('db/queries.sql', encoding='utf-8').read().split(';')
for i, q in enumerate(queries, 1):
    if q.strip() and 'SELECT' in q:
        rows = c.execute(q).fetchall()
        print(f'\nQuery {i}: {len(rows)} rows')
        for r in rows[:3]:
            print(r)
