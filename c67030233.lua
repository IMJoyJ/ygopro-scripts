--セイヴァー・デモン・ドラゴン
-- 效果：
-- 「救世龙」＋「红莲魔龙」＋调整以外的怪兽1只
-- 这张卡不会被卡的效果破坏。这张卡攻击的场合，伤害计算后把场上守备表示存在的怪兽全部破坏。1回合1次，可以直到结束阶段时把对方1只表侧表示怪兽的效果无效，这张卡的攻击力上升那只怪兽的攻击力数值。结束阶段时这张卡回到额外卡组，把自己墓地存在的1只「红莲魔龙」特殊召唤。
function c67030233.initial_effect(c)
	-- 声明这张同调怪兽的特定素材卡名列表：「救世龙」（21159309）与「红莲魔龙」（70902743）
	aux.AddMaterialCodeList(c,21159309,70902743)
	-- 设置同调召唤手续：「救世龙」＋「红莲魔龙」＋调整以外的怪兽1只
	aux.AddSynchroMixProcedure(c,c67030233.mfilter1,c67030233.mfilter2,nil,aux.NonTuner(nil),1,1)
	c:EnableReviveLimit()
	-- 这张卡攻击的场合，伤害计算后把场上守备表示存在的怪兽全部破坏。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(67030233,0))  --"守备怪兽全部破坏"
	e2:SetCategory(CATEGORY_DESTROY)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e2:SetCode(EVENT_BATTLED)
	e2:SetCondition(c67030233.descon)
	e2:SetTarget(c67030233.destg)
	e2:SetOperation(c67030233.desop)
	c:RegisterEffect(e2)
	-- 1回合1次，可以直到结束阶段时把对方1只表侧表示怪兽的效果无效，这张卡的攻击力上升那只怪兽的攻击力数值。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(67030233,1))  --"效果无效化"
	e3:SetCategory(CATEGORY_DISABLE+CATEGORY_ATKCHANGE)
	e3:SetType(EFFECT_TYPE_IGNITION)
	e3:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e3:SetCountLimit(1)
	e3:SetRange(LOCATION_MZONE)
	e3:SetTarget(c67030233.distg)
	e3:SetOperation(c67030233.disop)
	c:RegisterEffect(e3)
	-- 结束阶段时这张卡回到额外卡组，把自己墓地存在的1只「红莲魔龙」特殊召唤。
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(67030233,2))  --"返回额外卡组"
	e4:SetType(EFFECT_TYPE_TRIGGER_F+EFFECT_TYPE_FIELD)
	e4:SetCategory(CATEGORY_TOEXTRA+CATEGORY_SPECIAL_SUMMON)
	e4:SetRange(LOCATION_MZONE)
	e4:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e4:SetCountLimit(1)
	e4:SetCode(EVENT_PHASE+PHASE_END)
	e4:SetTarget(c67030233.sptg)
	e4:SetOperation(c67030233.spop)
	c:RegisterEffect(e4)
	-- 这张卡不会被卡的效果破坏。
	local e5=Effect.CreateEffect(c)
	e5:SetType(EFFECT_TYPE_SINGLE)
	e5:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e5:SetRange(LOCATION_MZONE)
	e5:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
	e5:SetValue(1)
	c:RegisterEffect(e5)
end
c67030233.material_type=TYPE_SYNCHRO
-- 同调素材1过滤函数：匹配卡号21159309（「救世龙」）
function c67030233.mfilter1(c)
	return c:IsCode(21159309)
end
-- 同调素材2过滤函数：匹配卡号70902743（「红莲魔龙」），且要求素材1与素材2中至少有1只为调整
function c67030233.mfilter2(c,syncard,c1)
	return c:IsCode(70902743) and (c:IsTuner(syncard) or c1:IsTuner(syncard))
end
-- e2效果的发动条件：检查这张卡是否为此次战斗的攻击怪兽
function c67030233.descon(e,tp,eg,ep,ev,re,r,rp)
	-- 确认效果持有卡正是当前进行攻击的怪兽（Duel.GetAttacker()）
	return e:GetHandler()==Duel.GetAttacker()
end
-- e2效果的过滤函数：筛选处于守备表示的怪兽
function c67030233.desfilter(c)
	return c:IsDefensePos()
end
-- e2效果的目标函数：必发效果chk==0恒为true，获取双方场上所有守备表示怪兽并设置CATEGORY_DESTROY操作信息
function c67030233.destg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 获取双方怪兽区域所有守备表示的怪兽
	local g=Duel.GetMatchingGroup(c67030233.desfilter,tp,LOCATION_MZONE,LOCATION_MZONE,nil)
	-- 设置操作信息：破坏获取到的守备表示怪兽组g（CATEGORY_DESTROY）
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,g:GetCount(),0,0)
end
-- e2效果的处理函数：获取双方场上全部守备表示怪兽并将其用效果破坏
function c67030233.desop(e,tp,eg,ep,ev,re,r,rp)
	-- 重新获取处理时双方怪兽区域所有守备表示怪兽
	local g=Duel.GetMatchingGroup(c67030233.desfilter,tp,LOCATION_MZONE,LOCATION_MZONE,nil)
	-- 将守备表示怪兽组g全部用效果破坏
	Duel.Destroy(g,REASON_EFFECT)
end
-- e3效果的目标函数：校验chkc对象转移及对方场上是否存在可被无效的表侧表示效果怪兽，选中后设置CATEGORY_DISABLE操作信息
function c67030233.distg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 对象转移校验：确认chkc位于对方怪兽区域且满足可无效的表侧效果怪兽条件
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(1-tp) and aux.NegateEffectMonsterFilter(chkc) end
	-- 检查对方怪兽区域是否存在至少1只可成为对象且满足aux.NegateEffectMonsterFilter的怪兽
	if chk==0 then return Duel.IsExistingTarget(aux.NegateEffectMonsterFilter,tp,0,LOCATION_MZONE,1,nil) end
	-- 向操作者tp发送选择提示“请选择要无效的卡”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DISABLE)  --"请选择要无效的卡"
	-- 让操作者tp在对方怪兽区域选择1只表侧表示效果怪兽作为对象
	local g=Duel.SelectTarget(tp,aux.NegateEffectMonsterFilter,tp,0,LOCATION_MZONE,1,1,nil)
	-- 设置操作信息：无效对象怪兽g的效果（CATEGORY_DISABLE）
	Duel.SetOperationInfo(0,CATEGORY_DISABLE,g,1,0,0)
end
-- e3效果的处理函数：若对象为表侧表示且与效果有关联，则记录其当前攻击力，直到结束阶段时将其效果无效，并使这张卡攻击力上升该数值
function c67030233.disop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取本次连锁指定的对方表侧表示怪兽tc
	local tc=Duel.GetFirstTarget()
	local c=e:GetHandler()
	if tc:IsFaceup() and tc:IsRelateToEffect(e) then
		local atk=tc:GetAttack()
		-- 直到结束阶段时把对象怪兽tc的效果无效（EFFECT_DISABLE，影响场上永续及适用效果）
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e1)
		-- 直到结束阶段时把对象怪兽tc的效果无效（EFFECT_DISABLE_EFFECT，影响其发动的效果连锁）
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_SINGLE)
		-- 【真实脚本缺陷 / YGO307】e2（EFFECT_DISABLE_EFFECT）缺少e2:SetValue(RESET_TURN_SET)。经核查ocgcore源码processor.cpp第2060-2069行与4109-4117行，当怪兽发动效果时引擎会动态生成EFFECT_DISABLE_CHAIN并设其reset_flag为RESET_EVENT | deffect->get_value()（或加RESET_CHAIN）。缺失SetValue(RESET_TURN_SET)时get_value()为0，导致该怪兽发动效果后若被盖成里侧表示，生成的EFFECT_DISABLE_CHAIN无法随里侧翻转而正确重置。
		e2:SetCode(EFFECT_DISABLE_EFFECT)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e2)
		if not c:IsRelateToEffect(e) or c:IsFacedown() then return end
		-- 这张卡的攻击力直到结束阶段时上升那只怪兽的攻击力数值（atk）
		local e3=Effect.CreateEffect(c)
		e3:SetType(EFFECT_TYPE_SINGLE)
		e3:SetCode(EFFECT_UPDATE_ATTACK)
		e3:SetValue(atk)
		e3:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_DISABLE+RESET_PHASE+PHASE_END)
		c:RegisterEffect(e3)
	end
end
-- e4效果的过滤函数：筛选卡号70902743（「红莲魔龙」）且可以被特殊召唤的怪兽
function c67030233.spfilter(c,e,tp)
	return c:IsCode(70902743) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- e4效果的目标函数：必发效果chk==0恒为true，校验chkc对象转移后以自己墓地1只「红莲魔龙」为对象，设置返回额外卡组与特殊召唤的操作信息
function c67030233.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and c67030233.spfilter(chkc,e,tp) end
	if chk==0 then return true end
	-- 向操作者tp发送选择提示“请选择要特殊召唤的卡”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让操作者tp在自己墓地选择1只可特殊召唤的「红莲魔龙」作为对象
	local g=Duel.SelectTarget(tp,c67030233.spfilter,tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
	-- 设置操作信息：将这张卡返回额外卡组（CATEGORY_TOEXTRA）
	Duel.SetOperationInfo(0,CATEGORY_TOEXTRA,e:GetHandler(),1,0,0)
	-- 设置操作信息：将对象怪兽g特殊召唤（CATEGORY_SPECIAL_SUMMON）
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
end
-- e4效果的处理函数：若这张卡仍有关联且为额外卡组怪兽，将其返回额外卡组成功后，把对象「红莲魔龙」特殊召唤到自己场上
function c67030233.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取本次连锁指定的自己墓地「红莲魔龙」tc
	local tc=Duel.GetFirstTarget()
	local c=e:GetHandler()
	-- 确认这张卡仍与效果有关联且为额外卡组怪兽，并将其用效果返回额外卡组
	if c:IsRelateToEffect(e) and c:IsExtraDeckMonster() and Duel.SendtoDeck(c,nil,SEQ_DECKTOP,REASON_EFFECT)~=0
		and c:IsLocation(LOCATION_EXTRA) and tc and tc:IsRelateToEffect(e) then
		-- 将作为对象的「红莲魔龙」tc以表侧表示特殊召唤到自己场上
		Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)
	end
end
