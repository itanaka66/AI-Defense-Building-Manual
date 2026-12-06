cd /opt/ai-defense-manager && grep -RInE 'sqlalchemy|sqlite3|create_engine|AsyncSession|sessionmaker|DATABASE_URL|postgres' app requirements.lock --exclude='*.pyc' | head -n 100
