# خلاصه نیازمندی‌های پروژه

سناریو:
- کارشناس پشتیبانی باگ ثبت می‌کند.
- مدیر محصول باگ را بررسی می‌کند.
- مهندس روی باگ کامنت می‌گذارد.

## جداول
1. Users
2. Bugs
3. Comments

## نقش کاربران
- support
- product_manager
- engineer

## فیلدهای اصلی Bug
- id
- title
- description
- status
- submitter_id
- reviewer_id
- created_at

## وضعیت‌ها
- submitted
- under_review
- approved
- rejected

## Relation اصلی
هر Bug می‌تواند چند Comment داشته باشد.

## Validation
فقط Product Manager می‌تواند وضعیت Bug را از submitted به وضعیت دیگری تغییر دهد.

## Permission
فقط Engineer می‌تواند Comment ایجاد کند.
