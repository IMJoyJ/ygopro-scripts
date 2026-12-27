--超重武者オン－32
-- 效果：
-- 这个卡名的①的方法的特殊召唤1回合只能有1次，②的效果1回合只能使用1次。
-- ①：自己墓地没有魔法·陷阱卡存在的场合，这张卡可以从手卡特殊召唤。
-- ②：自己墓地没有魔法·陷阱卡存在的场合，把这张卡解放，以对方墓地1张魔法·陷阱卡为对象才能发动。那张卡在自己场上盖放。这个效果盖放的卡从场上离开的场合除外。这个效果在对方回合也能发动。
function c10333641.initial_effect(c)
	-- ①：自己墓地没有魔法·陷阱卡存在的场合，这张卡可以从手卡特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_SPSUMMON_PROC)
	e1:SetProperty(EFFECT_FLAG_UNCOPYABLE)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,10333641+EFFECT_COUNT_CODE_OATH)
	e1:SetCondition(c10333641.spcon)
	c:RegisterEffect(e1)
	-- ②：自己墓地没有魔法·陷阱卡存在的场合，把这张卡解放，以对方墓地1张魔法·陷阱卡为对象才能发动。那张卡在自己场上盖放。这个效果盖放的卡从场上离开的场合除外。这个效果在对方回合也能发动。
	local e2=Effect.CreateEffect(c)
	e2:SetCategory(CATEGORY_SSET)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,10333642)
	e2:SetHintTiming(0,TIMING_END_PHASE)
	e2:SetCondition(c10333641.setcon)
	e2:SetCost(c10333641.setcost)
	e2:SetTarget(c10333641.settg)
	e2:SetOperation(c10333641.setop)
	c:RegisterEffect(e2)
end
-- ①②共通条件函数：确认自己墓地不存在魔法卡或陷阱卡。
function c10333641.setcon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查自己墓地是否没有任何魔法·陷阱卡。
	return not Duel.IsExistingMatchingCard(Card.IsType,tp,LOCATION_GRAVE,0,1,nil,TYPE_SPELL+TYPE_TRAP)
end
-- ①特殊召唤手续条件函数：当 c 为 nil 时返回 true，否则检查墓地无魔陷且自己主要怪兽区有空位。
function c10333641.spcon(e,c)
	if c==nil then return true end
	local tp=c:GetControler()
	-- 复用 s.setcon 判断自己墓地没有魔法·陷阱卡，并确认自己主要怪兽区有至少 1 个空位。
	return c10333641.setcon(e,tp) and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
end
-- ②效果代价函数：检查这张卡是否可被解放，并以代价原因解放自身。
function c10333641.setcost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:IsReleasable() end
	-- 以代价原因解放这张卡。
	Duel.Release(c,REASON_COST)
end
-- ②效果对象过滤函数：筛选魔法·陷阱卡，且无视格子限制可盖放，并且是场地魔法或自己魔陷区仍有空位。
function c10333641.setfilter(c,ft)
	return c:IsType(TYPE_SPELL+TYPE_TRAP) and c:IsSSetable(true) and (c:IsType(TYPE_FIELD) or ft>0)
end
-- ②效果取对象函数：检查对方墓地是否存在可盖放的魔法·陷阱卡，选择 1 张作为对象并登记离墓操作信息。
function c10333641.settg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 获取自己魔法·陷阱区的可用空格数。
	local ft=Duel.GetLocationCount(tp,LOCATION_SZONE)
	if chkc then return chkc:IsControler(1-tp) and chkc:IsLocation(LOCATION_GRAVE) and c10333641.setfilter(chkc,ft) end
	-- 发动检查：确认对方墓地至少存在 1 张满足盖放条件的魔法·陷阱卡。
	if chk==0 then return Duel.IsExistingTarget(c10333641.setfilter,tp,0,LOCATION_GRAVE,1,nil,ft) end
	-- 向发动玩家显示选择要盖放的卡的提示信息。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SET)  --"请选择要盖放的卡"
	-- 让发动玩家选择对方墓地 1 张魔法·陷阱卡作为对象。
	local g=Duel.SelectTarget(tp,c10333641.setfilter,tp,0,LOCATION_GRAVE,1,1,nil,ft)
	-- 设置操作信息：预计使对象卡（1 张）离开墓地。
	Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,g,1,0,0)
end
-- ②效果处理函数：若对象卡仍与效果有关联且成功盖放到自己场上，则对其附加离场除外的单卡重定向效果。
function c10333641.setop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁指定的唯一对象卡。
	local tc=Duel.GetFirstTarget()
	-- 判断对象卡仍与效果关联并尝试将其盖放到自己场上。
	if tc:IsRelateToEffect(e) and Duel.SSet(tp,tc)~=0 then
		-- 这个效果盖放的卡从场上离开的场合除外。（注：脚本缺陷 YGO340——动态施加的 EFFECT_LEAVE_FIELD_REDIRECT 缺少 EFFECT_FLAG_CANNOT_DISABLE，若离场前被效果无效则无法正确除外）
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_SINGLE)
		-- 真实脚本缺陷 YGO340：此处创建的单卡离场重定向效果 e1（EFFECT_LEAVE_FIELD_REDIRECT + RESETS_REDIRECT）未设置 e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)；若该盖放魔陷发动或留场后在离场前受到效果无效，重定向效果会被无效化导致其错误进入墓地而非除外，应补充 EFFECT_FLAG_CANNOT_DISABLE。
		e1:SetCode(EFFECT_LEAVE_FIELD_REDIRECT)
		e1:SetReset(RESET_EVENT+RESETS_REDIRECT)
		e1:SetValue(LOCATION_REMOVED)
		tc:RegisterEffect(e1,true)
	end
end
