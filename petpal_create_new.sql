CREATE TABLE "USER" (
    user_id        NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    full_name      VARCHAR2(100) NOT NULL,
    email          VARCHAR2(150) NOT NULL UNIQUE,
    phone          VARCHAR2(20)  NOT NULL,
    city           VARCHAR2(80)  NOT NULL,
    wallet_balance NUMBER(10,2)  DEFAULT 0.00,
    role           VARCHAR2(20)  CHECK (role IN ('OWNER','SITTER','BOTH','ADMIN'))
);

CREATE TABLE OWNER (
    owner_id             NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    user_id              NUMBER        NOT NULL,
    preferred_pet_size   VARCHAR2(20)  CHECK (preferred_pet_size IN ('SMALL','MEDIUM','LARGE','ANY')),
    emergency_contact    VARCHAR2(100),
    special_requirements VARCHAR2(500),
    UNIQUE (user_id)
);

CREATE TABLE SITTER (
    sitter_profile_id NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    user_id           NUMBER      NOT NULL,
    bio               VARCHAR2(500),
    experience_years  NUMBER(2)   DEFAULT 0,
    is_verified       CHAR(1)     DEFAULT 'N' CHECK (is_verified IN ('Y','N')),
    avg_rating        NUMBER(3,2) DEFAULT 0.00,
    UNIQUE (user_id)
);

CREATE TABLE ADMIN (
    admin_id       NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    user_id        NUMBER       NOT NULL,
    access_level   VARCHAR2(20) DEFAULT 'STANDARD' CHECK (access_level IN ('SUPER','STANDARD')),
    last_login     DATE,
    managed_region VARCHAR2(80),
    UNIQUE (user_id)
);

CREATE TABLE PET (
    pet_id   NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    owner_id NUMBER       NOT NULL,
    name     VARCHAR2(50) NOT NULL,
    species  VARCHAR2(30) NOT NULL,
    breed    VARCHAR2(50),
    age      NUMBER,
    CONSTRAINT fk_pet_owner FOREIGN KEY (owner_id) REFERENCES "USER"(user_id)
);

CREATE TABLE AVAILABILITY (
    slot_id      NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    sitter_id    NUMBER       NOT NULL,
    day_of_week  VARCHAR2(10) CHECK (day_of_week IN ('MON','TUE','WED','THU','FRI','SAT','SUN')),
    start_time   VARCHAR2(5)  NOT NULL,
    end_time     VARCHAR2(5)  NOT NULL,
    is_available CHAR(1)      DEFAULT 'Y' CHECK (is_available IN ('Y','N'))
);

CREATE TABLE SERVICE_CATEGORY (
    category_id  NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    service_name VARCHAR2(50)  NOT NULL UNIQUE,
    base_price   NUMBER(10,2)  NOT NULL
);

CREATE TABLE BOOKING (
    booking_id   NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    owner_id     NUMBER NOT NULL,
    sitter_id    NUMBER NOT NULL,
    pet_id       NUMBER NOT NULL,
    category_id  NUMBER NOT NULL,
    booking_date DATE   DEFAULT SYSDATE,
    status       VARCHAR2(20) DEFAULT 'PENDING'
                     CHECK (status IN ('PENDING','CONFIRMED','COMPLETED','CANCELLED')),
    CONSTRAINT fk_b_owner    FOREIGN KEY (owner_id)    REFERENCES "USER"(user_id),
    CONSTRAINT fk_b_sitter   FOREIGN KEY (sitter_id)   REFERENCES "USER"(user_id),
    CONSTRAINT fk_b_pet      FOREIGN KEY (pet_id)      REFERENCES PET(pet_id),
    CONSTRAINT fk_b_category FOREIGN KEY (category_id) REFERENCES SERVICE_CATEGORY(category_id)
);

CREATE TABLE PAYMENT (
    payment_id NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    booking_id NUMBER       NOT NULL UNIQUE,
    amount     NUMBER(10,2) NOT NULL,
    method     VARCHAR2(20) DEFAULT 'WALLET' CHECK (method IN ('WALLET','CARD','CASH')),
    paid_on    DATE DEFAULT SYSDATE,
    CONSTRAINT fk_pay_booking FOREIGN KEY (booking_id) REFERENCES BOOKING(booking_id)
);

CREATE TABLE REVIEW (
    review_id  NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    booking_id NUMBER       NOT NULL UNIQUE,
    rating     NUMBER(2,1)  CHECK (rating BETWEEN 1 AND 5),
    comments   VARCHAR2(500),
    CONSTRAINT fk_rev_booking FOREIGN KEY (booking_id) REFERENCES BOOKING(booking_id)
);