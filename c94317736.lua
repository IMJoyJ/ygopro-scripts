--極東秘泉郷
-- 效果：
-- 这个卡名的卡在1回合只能发动1张。
-- ①：双方玩家1回合1次，自己主要阶段2才能发动。自己回复500基本分，这个回合中，以下效果适用。
-- ●自己怪兽的召唤·特殊召唤不会被无效化。
-- ●包含把怪兽特殊召唤效果的怪兽的效果·魔法·陷阱卡由自己发动的场合，那个发动不会被无效化。
-- ●自己场上盖放的魔法·陷阱卡不会成为对方的效果的对象，不会被对方的效果破坏。
function c94317736.initial_effect(c)
	-- 永续魔陷/场地卡通用的“允许发动”空效果，无此效果则无法发动
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,94317736+EFFECT_COUNT_CODE_OATH)
	c:RegisterEffect(e1)
	-- ①：双方玩家1回合1次，自己主要阶段2才能发动。自己回复500基本分，这个回合中，以下效果适用。（注：e2 漏设 SetCategory(CATEGORY_RECOVER)，且 e4/e5 漏写 EFFECT_FLAG_SET_AVAILABLE 与 IsFacedown 过滤，详见第29/45行注释）
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_FZONE)
	e2:SetProperty(EFFECT_FLAG_BOTH_SIDE)
	e2:SetCountLimit(1)
	e2:SetCondition(c94317736.effcon)
	e2:SetOperation(c94317736.effop)
	c:RegisterEffect(e2)
end
-- ①效果的发动条件：当前阶段必须是主要阶段2（结合 EFFECT_TYPE_IGNITION 即仅能在自己的主要阶段2发动）。
function c94317736.effcon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查当前是否处于主要阶段2（PHASE_MAIN2）。
	return Duel.GetCurrentPhase()==PHASE_MAIN2
end
-- ①效果的处理函数：先让发动者回复500基本分，成功回复后在该回合注册召唤/特召防无效、特召相关卡发动防无效以及魔陷防取对象/防效破的残存效果。
function c94317736.effop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 【脚本缺陷 / YGO402】真实缺陷：本行必然执行 Duel.Recover(tp,500,REASON_EFFECT) 回复500基本分，但 e2 未调用 SetCategory(CATEGORY_RECOVER)。影响：依赖 e:IsHasCategory(CATEGORY_RECOVER) 判定的效果（如部分对抗回复效果的卡）无法正确识别本效果包含回复处理。正确写法应在 e2 注册时加上 e2:SetCategory(CATEGORY_RECOVER)。
	if Duel.Recover(tp,500,REASON_EFFECT)~=0 then
		-- ●自己怪兽的召唤·特殊召唤不会被无效化。（注册持续至回合结束的特殊召唤与召唤不能被无效的场地效果）
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_FIELD)
		e1:SetCode(EFFECT_CANNOT_DISABLE_SPSUMMON)
		e1:SetProperty(EFFECT_FLAG_IGNORE_RANGE+EFFECT_FLAG_SET_AVAILABLE)
		e1:SetReset(RESET_PHASE+PHASE_END)
		-- 向自己注册「特殊召唤不会被无效化」的回合残存场地效果。
		Duel.RegisterEffect(e1,tp)
		local e2=e1:Clone()
		e2:SetCode(EFFECT_CANNOT_DISABLE_SUMMON)
		-- 向自己注册「通常召唤不会被无效化」的回合残存场地效果。
		Duel.RegisterEffect(e2,tp)
		-- ●包含把怪兽特殊召唤效果的怪兽的效果·魔法·陷阱卡由自己发动的场合，那个发动不会被无效化。（注册持续至回合结束的发动不能被无效效果，通过 effectfilter 判断类别）
		local e3=Effect.CreateEffect(c)
		e3:SetType(EFFECT_TYPE_FIELD)
		e3:SetCode(EFFECT_CANNOT_INACTIVATE)
		e3:SetValue(c94317736.effectfilter)
		e3:SetReset(RESET_PHASE+PHASE_END)
		-- 向自己注册「包含特召效果的卡片发动不会被无效化」的回合残存场地效果。
		Duel.RegisterEffect(e3,tp)
		-- ●自己场上盖放的魔法·陷阱卡不会成为对方的效果的对象，不会被对方的效果破坏。【严重脚本缺陷】e4（及其 Clone 的 e5）存在两处与卡文完全相反的致命错误：1) SetProperty 缺少 EFFECT_FLAG_SET_AVAILABLE，经查 ocgcore/effect.cpp:508，缺少此标志时场上里侧表示卡直接返回 FALSE，导致盖放的魔陷完全不会受到保护；2) SetTarget 仅检查 IsType(TYPE_SPELL+TYPE_TRAP)，漏写了 Card.IsFacedown 过滤，导致表侧表示的魔陷反而被错误保护（包括本场地卡自身）！正确写法应加上 EFFECT_FLAG_SET_AVAILABLE，并将 SetTarget 改为同时判断 c:IsFacedown() and c:IsType(TYPE_SPELL+TYPE_TRAP)。
		local e4=Effect.CreateEffect(c)
		e4:SetType(EFFECT_TYPE_FIELD)
		e4:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
		e4:SetCode(EFFECT_CANNOT_BE_EFFECT_TARGET)
		e4:SetTargetRange(LOCATION_SZONE,0)
		-- 【脚本缺陷】e4 的目标过滤仅判断是否为魔法/陷阱卡（TYPE_SPELL+TYPE_TRAP），漏掉了 Card.IsFacedown（里侧盖放）条件，导致表侧表示的魔法·陷阱卡被错误纳入保护范围。
		e4:SetTarget(aux.TargetBoolFunction(Card.IsType,TYPE_SPELL+TYPE_TRAP))
		-- 设定对象限制的过滤值：使用 aux.tgoval，仅禁止成为对方的效果对象。
		e4:SetValue(aux.tgoval)
		e4:SetReset(RESET_PHASE+PHASE_END)
		-- 向自己注册「不会成为对方效果对象」的回合残存场地效果（因缺少 EFFECT_FLAG_SET_AVAILABLE 与 IsFacedown 过滤，实际错误保护了表侧魔陷而未保护盖放魔陷）。
		Duel.RegisterEffect(e4,tp)
		local e5=e4:Clone()
		e5:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
		-- 设定破坏限制的过滤值：使用 aux.indoval，仅防止被对方的效果破坏。
		e5:SetValue(aux.indoval)
		-- 向自己注册「不会被对方效果破坏」的回合残存场地效果（继承 e4，同样因缺少 EFFECT_FLAG_SET_AVAILABLE 与 IsFacedown 过滤而保护对象完全写反）。
		Duel.RegisterEffect(e5,tp)
	end
end
-- 定义发动防无效的过滤函数：判定当前连锁效果是否由自己发动、属于怪兽效果或魔陷卡的发动，且类别包含 CATEGORY_SPECIAL_SUMMON。
function c94317736.effectfilter(e,ct)
	local p=e:GetHandlerPlayer()
	-- 获取指定连锁编号 ct 对应的触发效果对象 te 与发动玩家 tp。
	local te,tp=Duel.GetChainInfo(ct,CHAININFO_TRIGGERING_EFFECT,CHAININFO_TRIGGERING_PLAYER)
	return p==tp and (te:IsActiveType(TYPE_MONSTER) or te:IsHasType(EFFECT_TYPE_ACTIVATE)) and te:IsHasCategory(CATEGORY_SPECIAL_SUMMON)
end
