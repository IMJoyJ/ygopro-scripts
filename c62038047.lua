--不知火の鍛師
-- 效果：
-- 「不知火的锻师」的①的效果1回合只能使用1次。
-- ①：场上的这张卡作为同调素材送去墓地的场合才能发动。从卡组把「不知火的锻师」以外的1张「不知火」卡加入手卡。
-- ②：这张卡被除外的场合才能发动。这个回合，自己的不死族怪兽不会被战斗破坏。
function c62038047.initial_effect(c)
	-- 「不知火的锻师」的①的效果1回合只能使用1次。①：场上的这张卡作为同调素材送去墓地的场合才能发动。从卡组把「不知火的锻师」以外的1张「不知火」卡加入手卡。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(62038047,0))  --"加入手牌"
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_BE_MATERIAL)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCountLimit(1,62038047)
	e1:SetCondition(c62038047.thcon)
	e1:SetTarget(c62038047.thtg)
	e1:SetOperation(c62038047.thop)
	c:RegisterEffect(e1)
	-- ②：这张卡被除外的场合才能发动。这个回合，自己的不死族怪兽不会被战斗破坏。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(62038047,1))
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_REMOVE)
	e2:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DELAY)
	e2:SetOperation(c62038047.operation)
	-- [Info/YGO400 需核实官方裁定，非已证实缺陷] 该效果为被除外时触发的可选诱发效果，仅施加本回合战阶相关的临时抗性（不会被战斗破坏），脚本未设置 aux.bpcon；已查官方 cid=12140 及关联 FAQ（17369/17425/18649），均未明示先攻第1回合、跳过战阶回合、主要阶段2或结束阶段能否发动。按 OCG 常见空发裁定原则，这些无法进入或已过战斗阶段的时段存在不可发动的疑虑；若后续确认需限制空发，应补充 aux.bpcon（不可直接用 Duel.IsAbleToEnterBP()，否则按 ocgcore/field.cpp:3673 会在战斗阶段/伤害步骤内返回 false，与 EFFECT_FLAG_DAMAGE_STEP 冲突）。
	c:RegisterEffect(e2)
end
-- 过滤卡组中的卡片：属于「不知火」字段（0xd9）、卡名不是「不知火的锻师」（62038047）且可以加入手卡
function c62038047.filter(c)
	return c:IsSetCard(0xd9) and not c:IsCode(62038047) and c:IsAbleToHand()
end
-- 发动条件检查：这张卡当前位于墓地、之前位于场上，且作为同调素材（REASON_SYNCHRO）被送去墓地
function c62038047.thcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsLocation(LOCATION_GRAVE) and c:IsPreviousLocation(LOCATION_ONFIELD) and r==REASON_SYNCHRO
end
-- ①效果目标处理：检测卡组中是否存在符合条件的「不知火」卡，并登记从卡组加入手卡的操作信息
function c62038047.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前确认：检查自己卡组中是否存在至少1张满足 filter 条件（非同名「不知火」卡且可加入手卡）的卡
	if chk==0 then return Duel.IsExistingMatchingCard(c62038047.filter,tp,LOCATION_DECK,0,1,nil) end
	-- 设置连锁操作信息：预告将从自己卡组把1张卡加入手卡
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
-- ①效果处理：提示自己从卡组选择1张满足 filter 条件的「不知火」卡，加入手卡并给对方确认
function c62038047.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 向自己发送选卡提示「请选择要加入手牌的卡」
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 让自己在卡组中选择1张满足 filter 条件的卡片
	local g=Duel.SelectMatchingCard(tp,c62038047.filter,tp,LOCATION_DECK,0,1,1,nil)
	if g:GetCount()>0 then
		-- 以效果原因（REASON_EFFECT）将选中的卡加入原本持有者手卡
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		-- 将加入手卡的卡展示给对方确认
		Duel.ConfirmCards(1-tp,g)
	end
end
-- ②效果处理：注册一个持续到回合结束时的玩家场地效果，使自己场上所有不死族怪兽不会被战斗破坏
function c62038047.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 这个回合，自己的不死族怪兽不会被战斗破坏。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_INDESTRUCTABLE_BATTLE)
	e1:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
	e1:SetTargetRange(LOCATION_MZONE,0)
	e1:SetTarget(c62038047.target)
	e1:SetReset(RESET_PHASE+PHASE_END)
	e1:SetValue(1)
	-- 将「不死族怪兽不会被战斗破坏」的临时场地效果注册给己方玩家 tp（持续至本回合结束）
	Duel.RegisterEffect(e1,tp)
end
-- 效果适用范围过滤：仅作用于种族为不死族（RACE_ZOMBIE）的怪兽（注：依官方 FAQ 17369，本回合后续变为不死族的怪兽也会适用）
function c62038047.target(e,c)
	return c:IsRace(RACE_ZOMBIE)
end
