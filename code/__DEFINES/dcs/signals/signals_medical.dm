// Запрос показаний на пациенте (datum/medical_scan/scan). Подписчик предлагает свой прок через scan.offer().
// Запрет отменяет весь снимок до чтения данных. COMSIG_HEALTH_SCAN отдельно уведомляет о ручном осмотре.
#define COMSIG_LIVING_MEDICAL_SCAN "living_medical_scan"
	#define COMPONENT_SCAN_BLOCKED (1<<0)
	#define COMPONENT_SCAN_UNSTABLE (1<<1)
	#define COMPONENT_SCAN_HEART_FAILURE (1<<2)

// Медицинский режим можно совмещать с химическим. Краткий режим нужен трикодеру.
#define MEDICAL_SCAN_HEALTH (1<<0)
#define MEDICAL_SCAN_CHEMISTRY (1<<1)
#define MEDICAL_SCAN_WOUNDS (1<<2)
#define MEDICAL_SCAN_BRIEF (1<<3)
// Автоматика сравнивает абсолютное здоровье с порогом. Настенный экран дополнительно запрашивает силуэт и шкалы.
#define MEDICAL_SCAN_SENSOR (1<<4)
#define MEDICAL_SCAN_MONITOR (1<<5)

// На владельце перед учётом утомления в конкретной конечности (часть, величина). Физический урон сохраняется.
#define COMSIG_CARBON_CHECK_LIMB_STAMINA "carbon_check_limb_stamina"
	#define COMPONENT_BLOCK_LIMB_STAMINA (1<<0)

// Сигналы на самой части. Повреждение и установка приходят после обновления состояния.
#define COMSIG_BODYPART_DAMAGED "bodypart_damaged"
#define COMSIG_BODYPART_ATTACHED "bodypart_attached"
// До снятия с владельца (замена без последствий).
#define COMSIG_BODYPART_REMOVING "bodypart_removing"
// Запрос перед расчленением (владелец, тип урона, добровольное отделение). Запрет старше остальных ответов.
#define COMSIG_BODYPART_CHECK_DISMEMBER "bodypart_check_dismember"
	#define COMPONENT_LIMB_DISMEMBER_BLOCKED (1<<0)
	#define COMPONENT_LIMB_NO_BLEED (1<<1)
	#define COMPONENT_LIMB_DISMEMBER_FATAL (1<<2)

// Способы лечения конкретной части (физический урон, ожог, утомление, ремонт, органика, принудительно).
#define COMSIG_BODYPART_CHECK_HEALING "bodypart_check_healing"
	#define COMPONENT_LIMB_HEAL_ORGANIC (1<<0)
	#define COMPONENT_LIMB_HEAL_ROBOTIC (1<<1)
	#define COMPONENT_LIMB_HEAL_BLOCKED (1<<2)

// Сигналы на пациенте. Запрос не меняет общий образец операции из реестра.
// (операция, хирург, инструмент, зона доступа, идентификатор места, конечность)
#define COMSIG_MOB_CHECK_SURGERY "mob_check_surgery"
	#define COMPONENT_CANCEL_SURGERY (1<<0)
// (экземпляр операции, изменяемый список типов этапов). Можно вернуть COMPONENT_CANCEL_SURGERY.
#define COMSIG_MOB_SURGERY_PLAN "mob_surgery_plan"
// (зарегистрированная операция, зона доступа, конечность, идентификатор места)
#define COMSIG_MOB_SURGERY_STARTED "mob_surgery_started"
// (операция, выполненный этап, хирург, инструмент). Предмет к этому моменту мог израсходоваться.
#define COMSIG_MOB_SURGERY_STEP_SUCCESS "mob_surgery_step_success"

// Только после подтверждённого переноса исходного разума в клона (разум, вид из записи сканера).
#define COMSIG_CARBON_CLONE_MIND_RESTORED "carbon_clone_mind_restored"

// Стимуляция отказавших органов (общая величина восстановления, таблица величин по ролям).
#define COMSIG_CARBON_STIMULATE_ORGANS "carbon_stimulate_organs"
// После копирования ДНК в извлечённый мозг. Аргументы — мозг и его носитель личности.
#define COMSIG_CARBON_BRAIN_SNAPSHOT "carbon_brain_snapshot"

// Проверка источника питания электродов перед действием и после ожидания (хирург).
#define COMSIG_DEFIBRILLATOR_CHECK "defib_check"
// После состоявшегося разряда. Внешний модуль сам управляет расходом и перезарядкой.
#define COMSIG_DEFIBRILLATOR_SUCCESS "defib_success"
	#define COMPONENT_DEFIB_STOP (1<<0)
