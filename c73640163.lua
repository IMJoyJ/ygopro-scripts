--ペンギン僧侶
-- 效果：
-- 这个卡名的①的效果1回合只能使用1次。
-- ①：「企鹅」怪兽被对方从自己的怪兽区域送去自己墓地的场合，以那之内的1只为对象才能发动（伤害步骤也能发动）。这张卡从手卡丢弃，作为对象的怪兽里侧守备表示特殊召唤。
-- ②：1回合1次，以自己场上1只「企鹅」怪兽为对象才能发动。那只怪兽的攻击力直到回合结束时上升600，自己回复600基本分。
function c73640163.initial_effect(c)
	-- ①：「企鹅」怪兽被对方从自己的怪兽区域送去自己墓地的场合，以那之内的1只为对象才能发动（伤害步骤也能发动）。这张卡从手卡丢弃，作为对象的怪兽里侧守备表示特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(73640163,0))  --"丢弃并特殊召唤"
	e1:SetCategory(CATEGORY_HANDES_SELF+CATEGORY_SPECIAL_SUMMON+CATEGORY_MSET)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_TO_GRAVE)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_DELAY+EFFECT_FLAG_DAMAGE_STEP)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,73640163)
	e1:SetCondition(c73640163.spcon)
	e1:SetTarget(c73640163.sptg)
	e1:SetOperation(c73640163.spop)
	c:RegisterEffect(e1)
	-- ②：1回合1次，以自己场上1只「企鹅」怪兽为对象才能发动。那只怪兽的攻击力直到回合结束时上升600，自己回复600基本分。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(73640163,1))
	e2:SetCategory(CATEGORY_ATKCHANGE+CATEGORY_RECOVER)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_MZONE)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetCountLimit(1)
	e2:SetTarget(c73640163.atktg)
	e2:SetOperation(c73640163.atkop)
	c:RegisterEffect(e2)
end
-- 定义①效果的诱发条件筛选函数：检查被送墓的卡是否为「企鹅」怪兽、当前控制者为 tp（即进入自己墓地）、原因玩家为对方（1-tp）、原控制者为 tp 且先前位置为怪兽区域。
function c73640163.cfilter(c,tp)
	return c:IsType(TYPE_MONSTER) and c:IsSetCard(0x5a)
		and c:IsControler(tp) and c:GetReasonPlayer()==1-tp
		and c:IsPreviousControler(tp) and c:IsPreviousLocation(LOCATION_MZONE)
end
-- 定义①效果的发动条件函数：检查事件卡片组 eg 中是否存在至少 1 张满足 cfilter 条件的「企鹅」怪兽。
function c73640163.spcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(c73640163.cfilter,1,nil,tp)
end
-- 定义①效果的对象筛选函数：检查卡片能否以里侧守备表示特殊召唤，且属于本次满足送墓条件的那批怪兽 g。
function c73640163.spfilter(c,e,tp,g)
	return c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEDOWN_DEFENSE) and g:IsContains(c)
end
-- 定义①效果的目标处理函数：筛选满足条件的送墓「企鹅」怪兽并校验/选择 1 只作为里侧守备表示特召的对象。
function c73640163.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	local g=eg:Filter(c73640163.cfilter,nil,tp)
	if chkc then return c73640163.spfilter(chkc,e,tp,g) end
	-- 发动前检查：确认自己怪兽区至少有 1 个空位。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 发动前检查：确认自己墓地至少存在 1 只同时满足 g 与里侧守备特召条件的对象怪兽。
		and Duel.IsExistingTarget(c73640163.spfilter,tp,LOCATION_GRAVE,0,1,nil,e,tp,g) end
	-- 向自己玩家发送选择提示：请选择要特殊召唤的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让自己在墓地选择 1 只满足 spfilter 条件的「企鹅」怪兽作为效果对象。
	local sg=Duel.SelectTarget(tp,c73640163.spfilter,tp,LOCATION_GRAVE,0,1,1,nil,e,tp,g)
	-- 登记当前连锁将特殊召唤对象怪兽 sg（数量 1）的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,sg,1,0,0)
	-- 登记当前连锁将丢弃手卡的本卡自身（CATEGORY_HANDES_SELF，数量 1）的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_HANDES_SELF,e:GetHandler(),1,0,0)
end
-- 定义①效果的实际处理函数：丢弃手卡的本卡，将对象怪兽里侧守备表示特殊召唤，并向对方确认该怪兽。
function c73640163.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取当前连锁的唯一对象怪兽 tc。
	local tc=Duel.GetFirstTarget()
	-- 检查本卡仍与本效果相关，并将其作为效果从手卡丢弃（REASON_EFFECT+REASON_DISCARD）且成功送去墓地。
	if c:IsRelateToEffect(e) and Duel.SendtoGrave(c,REASON_EFFECT+REASON_DISCARD)~=0
		-- 检查对象怪兽 tc 仍与本效果相关，并将其以里侧守备表示特殊召唤到自己场上。
		and tc:IsRelateToEffect(e) and Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEDOWN_DEFENSE)>0 then
		-- 向对方玩家确认被里侧守备表示特殊召唤的怪兽 tc。
		Duel.ConfirmCards(1-tp,tc)
	end
end
-- 定义②效果的对象筛选函数：表侧表示的「企鹅」怪兽（0x5a）。
function c73640163.filter(c)
	return c:IsFaceup() and c:IsSetCard(0x5a)
end
-- 定义②效果的目标处理函数：选择自己场上 1 只表侧表示「企鹅」怪兽，并设置回复基本分的目标玩家与数值（【缺陷提醒】第 63 行 chkc 校验漏写控制者限定）。
function c73640163.atktg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 【真实缺陷 / YGO304】对象转移校验缺少 chkc:IsControler(tp) 限定，与同函数 Duel.IsExistingTarget/Duel.SelectTarget 只取自己场上（LOCATION_MZONE,0）矛盾！当暗迁士等转移效果对象的卡片触发校验时，可能非法将对象转移至对方场上的表侧表示「企鹅」怪兽；应改为 if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and c73640163.filter(chkc) end。
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and c73640163.filter(chkc) end
	-- 发动前检查：确认自己怪兽区至少存在 1 只满足 filter 条件的「企鹅」怪兽。
	if chk==0 then return Duel.IsExistingTarget(c73640163.filter,tp,LOCATION_MZONE,0,1,nil) end
	-- 向自己玩家发送选择提示：请选择表侧表示的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
	-- 让自己在自己场上选择 1 只表侧表示「企鹅」怪兽作为效果对象。
	Duel.SelectTarget(tp,c73640163.filter,tp,LOCATION_MZONE,0,1,1,nil)
	-- 将当前连锁的对象玩家设置为自己（tp），用于后续基本分回复。
	Duel.SetTargetPlayer(tp)
	-- 将当前连锁的对象参数设置为 600，作为回复的基本分数值。
	Duel.SetTargetParam(600)
	-- 登记当前连锁将使玩家 tp 回复 600 基本分的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_RECOVER,nil,0,tp,600)
end
-- 定义②效果的实际处理函数：使对象怪兽攻击力直到回合结束时上升 600，并回复自己 600 基本分。
function c73640163.atkop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁的唯一对象怪兽 tc。
	local tc=Duel.GetFirstTarget()
	if tc:IsFaceup() and tc:IsRelateToEffect(e) and not tc:IsImmuneToEffect(e) then
		-- 那只怪兽的攻击力直到回合结束时上升600。
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_ATTACK)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetValue(600)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e1)
		-- 从当前连锁信息中读取目标玩家 p 和回复数值 d（600）。
		local p,d=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER,CHAININFO_TARGET_PARAM)
		-- 以效果原因让玩家 p 回复 d（600）点基本分。
		Duel.Recover(p,d,REASON_EFFECT)
	end
end
