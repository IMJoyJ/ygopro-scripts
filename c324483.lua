--極炎の剣士
-- 效果：
-- 「炎之剑士」＋「斗气炎斩龙」
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：以对方场上1只怪兽为对象才能发动（这张卡有装备卡装备的场合，这个效果在对方回合也能发动）。那只怪兽破坏，给与对方500伤害。
-- ②：这张卡进行战斗的伤害步骤开始时才能发动。这张卡的攻击力直到回合结束时变成2倍。这个回合的结束阶段这张卡破坏。
local s,id,o=GetID()
-- 注册融合召唤手续以及①（无装备时为起动效果，有装备时为二速诱发即时效果）和②（进行战斗的伤害步骤开始时攻击力翻倍并在结束阶段自毁）效果
function s.initial_effect(c)
	c:EnableReviveLimit()
	-- 添加融合召唤手续：以「炎之剑士」（45231177）＋「斗气炎斩龙」（36319131）作为融合素材，允许替代素材并可作为融合召唤目标
	aux.AddFusionProcCode2(c,45231177,36319131,true,true)
	-- ①：以对方场上1只怪兽为对象才能发动（这张卡有装备卡装备的场合，这个效果在对方回合也能发动）。那只怪兽破坏，给与对方500伤害。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"破坏对方怪兽"
	e1:SetCategory(CATEGORY_DESTROY+CATEGORY_DAMAGE)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.descon1)
	e1:SetTarget(s.destg)
	e1:SetOperation(s.desop)
	c:RegisterEffect(e1)
	local e2=e1:Clone()
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetHintTiming(0,TIMINGS_CHECK_MONSTER)
	e2:SetCondition(s.descon2)
	c:RegisterEffect(e2)
	-- ②：这张卡进行战斗的伤害步骤开始时才能发动。这张卡的攻击力直到回合结束时变成2倍。这个回合的结束阶段这张卡破坏。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1))  --"攻击力翻倍"
	e3:SetCategory(CATEGORY_ATKCHANGE)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_BATTLE_START)
	e3:SetCountLimit(1,id+o)
	e3:SetCondition(s.atkcon)
	e3:SetOperation(s.atkop)
	c:RegisterEffect(e3)
end
-- ①起动效果的发动条件：检查这张卡当前没有装备任何装备卡
function s.descon1(e,tp,eg,ep,ev,re,r,rp)
	local g=e:GetHandler():GetEquipGroup()
	return g:GetCount()==0
end
-- ①诱发即时效果的发动条件：检查这张卡当前装备有至少1张装备卡
function s.descon2(e,tp,eg,ep,ev,re,r,rp)
	local g=e:GetHandler():GetEquipGroup()
	return g:GetCount()>0
end
-- ①效果发动条件与取对象处理：检查对方怪兽区存在可成为对象的怪兽；发动时选定1只并设置破坏与500伤害的操作信息
function s.destg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(1-tp) end
	-- 判定对方场上是否存在至少1只可成为本效果对象的怪兽
	if chk==0 then return Duel.IsExistingTarget(nil,tp,0,LOCATION_MZONE,1,nil) end
	-- 向发动玩家tp发送选择提示，提示内容为「请选择要破坏的卡」
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	-- 让玩家tp从对方怪兽区选择1只怪兽作为破坏对象
	local g=Duel.SelectTarget(tp,nil,tp,0,LOCATION_MZONE,1,1,nil)
	-- 设置破坏操作信息，预计破坏选定的1只对象怪兽
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,0,0)
	-- 设置伤害操作信息，预计给予对方玩家（1-tp）500点伤害
	Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,500)
end
-- ①效果处理函数：若对象卡仍与效果保持联系且为怪兽，将其破坏，成功破坏时给与对方500伤害（两项处理视为同时发生）
function s.desop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁指定的对方怪兽对象卡
	local tc=Duel.GetFirstTarget()
	-- 若对象仍与效果保持联系且为怪兽，将其以效果原因破坏并检查是否破坏成功（非0）
	if tc:IsRelateToEffect(e) and tc:IsType(TYPE_MONSTER) and Duel.Destroy(tc,REASON_EFFECT)~=0 then
		-- 以效果原因给与对方玩家（1-tp）500点伤害
		Duel.Damage(1-tp,500,REASON_EFFECT)
	end
end
-- ②效果发动条件：检查这张卡当前是否与战斗相关联
function s.atkcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsRelateToBattle()
end
-- ②效果处理函数：将自身攻击力直到回合结束时变为当前的2倍，并在自身注册标识效果与场地区域持续效果以在本回合结束阶段将其破坏（注：第69行攻击力变化效果缺少RESET_DISABLE）
function s.atkop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) then
		-- 这张卡的攻击力直到回合结束时变成2倍。（注：第69行SetReset缺少RESET_DISABLE，按官方补足信息与FAQ 18191存在无效解除后攻击力回弹风险）
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_SET_ATTACK_FINAL)
		-- 【真实缺陷 YGO401】仅作用于自身的攻击力变化效果未包含RESET_DISABLE；据本卡官方补足信息与FAQ 18191，自身效果被无限泡影/效果遮蒙者/技能抽取等无效时攻击力翻倍的适用应永久消失，缺少RESET_DISABLE会导致在技抽离场或结束阶段无效先于本效果解除时攻击力错误回弹。应在SetReset中补充+RESET_DISABLE
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		e1:SetValue(c:GetAttack()*2)
		c:RegisterEffect(e1)
		local fid=c:GetFieldID()
		c:RegisterFlagEffect(id,RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END,0,1,fid)
		local sg=Group.FromCards(c)
		sg:KeepAlive()
		-- 这个回合的结束阶段这张卡破坏。（通过场地区域持续效果与标识效果fid校验实现，若这张卡离场或变为里侧则不再破坏）
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		e2:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
		e2:SetCode(EVENT_PHASE+PHASE_END)
		e2:SetReset(RESET_PHASE+PHASE_END)
		e2:SetCountLimit(1)
		e2:SetLabel(fid)
		e2:SetLabelObject(sg)
		e2:SetCondition(s.descon3)
		e2:SetOperation(s.desop3)
		-- 在决斗全局注册以tp为准的结束阶段自毁持续效果e2
		Duel.RegisterEffect(e2,tp)
	end
end
-- 筛选函数：判断卡片是否仍持有与指定fieldID（fid）相匹配的标识效果
function s.desfilter(c,fid)
	return c:GetFlagEffectLabel(id)==fid
end
-- 结束阶段自毁条件检查：若卡片组中的这张卡已不再持有对应fid的标识（例如已离场或变为里侧），则释放卡片组、重置e2并返回false；否则返回true
function s.descon3(e,tp,eg,ep,ev,re,r,rp)
	local g=e:GetLabelObject()
	if not g:IsExists(s.desfilter,1,nil,e:GetLabel()) then
		g:DeleteGroup()
		e:Reset()
		return false
	else return true end
end
-- 结束阶段自毁处理函数：筛出仍持有对应fid的卡片，释放记录用的卡片组并将该卡以效果原因破坏
function s.desop3(e,tp,eg,ep,ev,re,r,rp)
	local g=e:GetLabelObject()
	local dg=g:Filter(s.desfilter,nil,e:GetLabel())
	g:DeleteGroup()
	-- 以效果原因破坏自身（dg）
	Duel.Destroy(dg,REASON_EFFECT)
end
