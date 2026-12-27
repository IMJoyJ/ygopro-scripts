--転生炎獣エメラルド・イーグル
-- 效果：
-- 「转生炎兽的降临」降临。
-- ①：这张卡使用自己场上的「转生炎兽 翠玉鹰」作仪式召唤成功时才能发动。对方场上的特殊召唤的怪兽全部破坏。
-- ②：1回合1次，把自己场上1只「转生炎兽」连接怪兽解放才能发动。这个回合，这张卡得到以下效果。
-- ●这张卡和对方怪兽进行战斗的伤害步骤开始时发动。那只对方怪兽破坏，给与对方那个原本攻击力数值的伤害。
function c16313112.initial_effect(c)
	-- 登记本卡效果文本中记述的卡名「转生炎兽的降临」（38784726）
	aux.AddCodeList(c,38784726)
	c:EnableReviveLimit()
	-- ①：这张卡使用自己场上的「转生炎兽 翠玉鹰」作仪式召唤成功时才能发动。对方场上的特殊召唤的怪兽全部破坏。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(16313112,0))
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCategory(CATEGORY_DESTROY)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetCondition(c16313112.descon)
	e1:SetTarget(c16313112.destg)
	e1:SetOperation(c16313112.desop)
	c:RegisterEffect(e1)
	-- 注册素材检查效果（EFFECT_MATERIAL_CHECK），用于在仪式召唤时检查素材中是否包含自己场上的「转生炎兽 翠玉鹰」并将结果写入 e1 的 Label
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetCode(EFFECT_MATERIAL_CHECK)
	e2:SetValue(c16313112.valcheck)
	e2:SetLabelObject(e1)
	c:RegisterEffect(e2)
	-- ②：1回合1次，把自己场上1只「转生炎兽」连接怪兽解放才能发动。这个回合，这张卡得到以下效果。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(16313112,1))
	e3:SetType(EFFECT_TYPE_IGNITION)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCountLimit(1)
	e3:SetCost(c16313112.effcost)
	e3:SetOperation(c16313112.effop)
	c:RegisterEffect(e3)
end
-- ①效果的发动条件函数：本卡须为仪式召唤出场且素材检查标记 Label 等于 1
function c16313112.descon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_RITUAL) and e:GetLabel()==1
end
-- ①效果的目标检查与信息申报函数：确认对方场上有特殊召唤的怪兽并登记全部破坏信息
function c16313112.destg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前检查对方怪兽区是否至少存在1只特殊召唤的怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(Card.IsSummonType,tp,0,LOCATION_MZONE,1,nil,SUMMON_TYPE_SPECIAL) end
	-- 获取对方怪兽区当前所有特殊召唤的怪兽组 g
	local g=Duel.GetMatchingGroup(Card.IsSummonType,tp,0,LOCATION_MZONE,nil,SUMMON_TYPE_SPECIAL)
	-- 申报效果操作信息：预计破坏对方场上全部特殊召唤的怪兽
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,g:GetCount(),0,0)
end
-- ①效果的处理函数：获取对方场上所有特殊召唤的怪兽并全部破坏
function c16313112.desop(e,tp,eg,ep,ev,re,r,rp)
	-- 处理时重新获取对方怪兽区所有特殊召唤的怪兽组 g
	local g=Duel.GetMatchingGroup(Card.IsSummonType,tp,0,LOCATION_MZONE,nil,SUMMON_TYPE_SPECIAL)
	-- 以效果原因（REASON_EFFECT）将对方场上所有特殊召唤的怪兽破坏
	Duel.Destroy(g,REASON_EFFECT)
end
-- 素材检查过滤函数：判定素材是否为控制者自己场上（IsOnField）的「转生炎兽 翠玉鹰」（16313112）
function c16313112.valfilter(c,tp)
	return c:IsCode(16313112) and c:IsOnField() and c:IsControler(tp)
end
-- 素材检查回调：遍历仪式素材，若包含符合 valfilter 的怪兽则将 e1 的 Label 设为 1，否则设为 0
function c16313112.valcheck(e,c)
	local g=c:GetMaterial()
	local tp=c:GetControler()
	if g:IsExists(c16313112.valfilter,1,nil,tp) then
		e:GetLabelObject():SetLabel(1)
	else
		e:GetLabelObject():SetLabel(0)
	end
end
-- ②效果代价的过滤函数：须为「转生炎兽」（0x119）连接怪兽
function c16313112.cfilter(c)
	return c:IsSetCard(0x119) and c:IsType(TYPE_LINK)
end
-- ②效果的发动代价函数：检查并选择自己场上1只符合条件的「转生炎兽」连接怪兽解放
function c16313112.effcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前检查自己场上是否至少有1只符合 cfilter 且可解放的怪兽
	if chk==0 then return Duel.CheckReleaseGroup(tp,c16313112.cfilter,1,nil) end
	-- 让玩家从自己场上选择1只符合 cfilter 条件的怪兽进行解放
	local g=Duel.SelectReleaseGroup(tp,c16313112.cfilter,1,1,nil)
	-- 以代价原因（REASON_COST）解放所选怪兽
	Duel.Release(g,REASON_COST)
end
-- ②效果的处理函数：若本卡仍表侧表示且与本效果相关联，则赋予本卡直到回合结束的战破烧血诱发效果
function c16313112.effop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsFaceup() and c:IsRelateToEffect(e) then
		-- ●这张卡和对方怪兽进行战斗的伤害步骤开始时发动。那只对方怪兽破坏，给与对方那个原本攻击力数值的伤害。
		local e1=Effect.CreateEffect(c)
		e1:SetDescription(aux.Stringid(16313112,2))
		e1:SetCategory(CATEGORY_DESTROY+CATEGORY_DAMAGE)
		e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
		e1:SetCode(EVENT_BATTLE_START)
		e1:SetCondition(c16313112.descon2)
		e1:SetTarget(c16313112.destg2)
		e1:SetOperation(c16313112.desop2)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		c:RegisterEffect(e1)
	end
end
-- 所获得效果的条件函数：确定与本卡进行战斗的对方怪兽并存入 LabelObject
function c16313112.descon2(e,tp,eg,ep,ev,re,r,rp)
	-- 先取得此次战斗的攻击对象怪兽 d
	local d=Duel.GetAttackTarget()
	-- 若攻击对象是本卡自身（即对方主动攻击本卡），则改取攻击怪兽为对战的对方怪兽 d
	if d==e:GetHandler() then d=Duel.GetAttacker() end
	e:SetLabelObject(d)
	return d~=nil
end
-- 所获得效果的目标与信息申报函数：登记破坏对方怪兽 d 及给予其原本攻击力数值伤害的信息
function c16313112.destg2(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	local d=e:GetLabelObject()
	-- 申报效果操作信息：预计破坏对战的对方怪兽 d
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,d,1,0,0)
	-- 申报效果操作信息：预计给予对方 d 原本攻击力数值的伤害
	Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,d:GetBaseAttack())
end
-- 所获得效果的处理函数：记录对方怪兽原本攻击力，若其仍参与战斗且被成功破坏且数值大于0则给予对方等量效果伤害
function c16313112.desop2(e,tp,eg,ep,ev,re,r,rp)
	local d=e:GetLabelObject()
	local dam=d:GetBaseAttack()
	-- 确认对战怪兽 d 仍与本次战斗相关联，成功以效果破坏之且缓存的原本攻击力 dam 大于 0
	if d:IsRelateToBattle() and Duel.Destroy(d,REASON_EFFECT)~=0 and dam>0 then
		-- 以效果原因（REASON_EFFECT）给予对方 dam 点伤害
		Duel.Damage(1-tp,dam,REASON_EFFECT)
	end
end
