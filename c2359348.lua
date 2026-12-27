--ペンデュラム・エリア
-- 效果：
-- ①：自己场上的怪兽只有灵摆怪兽的场合，以自己的灵摆区域2张卡为对象才能发动。那2张卡破坏，这个回合双方不能作灵摆召唤以外的特殊召唤。
function c2359348.initial_effect(c)
	-- ①：自己场上的怪兽只有灵摆怪兽的场合，以自己的灵摆区域2张卡为对象才能发动。那2张卡破坏，这个回合双方不能作灵摆召唤以外的特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCondition(c2359348.condition)
	e1:SetTarget(c2359348.target)
	e1:SetOperation(c2359348.activate)
	c:RegisterEffect(e1)
end
-- 过滤函数：筛选表侧表示的灵摆怪兽。
function c2359348.cfilter(c)
	return c:IsFaceup() and c:IsType(TYPE_PENDULUM)
end
-- 发动条件函数：检查自己怪兽区至少有1只怪兽，且全部怪兽都是表侧表示的灵摆怪兽。
function c2359348.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 获取自己怪兽区的所有怪兽卡片组。
	local g=Duel.GetFieldGroup(tp,LOCATION_MZONE,0)
	return g:GetCount()>0 and g:FilterCount(c2359348.cfilter,nil)==g:GetCount()
end
-- 目标选择函数：确认自己灵摆区域存在2张可作为对象的卡，将其设为对象并设置破坏操作信息。
function c2359348.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return false end
	-- 检查自己灵摆区域是否存在2张可成为效果对象的卡。
	if chk==0 then return Duel.IsExistingTarget(nil,tp,LOCATION_PZONE,0,2,nil) end
	-- 获取自己灵摆区域的全部卡片组。
	local g=Duel.GetFieldGroup(tp,LOCATION_PZONE,0)
	-- 将自己灵摆区域的2张卡设为当前连锁的对象卡。
	Duel.SetTargetCard(g)
	-- 设置破坏的操作信息（目标为g中的2张灵摆区域卡，数量2）。
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,2,0,0)
end
-- 效果处理函数：若2张对象卡仍与效果保持联系且均被成功破坏，则注册本回合双方不能进行灵摆召唤以外的特殊召唤的限制效果。
function c2359348.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁指定的全部对象卡片组。
	local g=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS)
	local sg=g:Filter(Card.IsRelateToEffect,nil,e)
	-- 【脚本缺陷/YGO402】检查仍有2张对象卡与效果保持联系并以效果破坏这2张卡，均成功破坏时继续施加特召限制；但效果 e1 完全未调用 SetCategory(CATEGORY_DESTROY)（虽在 target 中已设置 CATEGORY_DESTROY 的 SetOperationInfo，仍会导致依赖 Effect:IsHasCategory 的判定无法识别破坏分类）。
	if sg:GetCount()==2 and Duel.Destroy(sg,REASON_EFFECT)==2 then
		-- 这个回合双方不能作灵摆召唤以外的特殊召唤。
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_FIELD)
		e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
		e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
		e1:SetReset(RESET_PHASE+PHASE_END)
		e1:SetTargetRange(1,1)
		e1:SetTarget(c2359348.splimit)
		-- 将双方只能进行灵摆召唤的特殊召唤限制效果注册到场地（全局）中。
		Duel.RegisterEffect(e1,tp)
	end
end
-- 特殊召唤限制函数：返回true禁止所有召唤类型不包含灵摆召唤(SUMMON_TYPE_PENDULUM)的特殊召唤。
function c2359348.splimit(e,c,sump,sumtype,sumpos,targetp,se)
	return bit.band(sumtype,SUMMON_TYPE_PENDULUM)~=SUMMON_TYPE_PENDULUM
end
