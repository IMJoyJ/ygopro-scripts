--炎神－不知火
-- 效果：
-- 不死族调整＋调整以外的不死族怪兽1只以上
-- 自己对「炎神-不知火」1回合只能有1次特殊召唤。
-- ①：这张卡特殊召唤成功的场合才能发动。从自己墓地的卡以及除外的自己的卡之中选不死族同调怪兽任意数量回到额外卡组。那之后，可以选回去数量的对方场上的卡破坏。
-- ②：自己场上的不死族怪兽被战斗·效果破坏的场合，可以作为代替把自己墓地1只「不知火」怪兽除外。
function c59843383.initial_effect(c)
	c:SetSPSummonOnce(59843383)
	-- 不死族调整＋调整以外的不死族怪兽1只以上（添加同调召唤手续）
	aux.AddSynchroProcedure(c,aux.FilterBoolFunction(Card.IsRace,RACE_ZOMBIE),aux.NonTuner(Card.IsRace,RACE_ZOMBIE),1)
	c:EnableReviveLimit()
	-- ①：这张卡特殊召唤成功的场合才能发动。从自己墓地的卡以及除外的自己的卡之中选不死族同调怪兽任意数量回到额外卡组。那之后，可以选回去数量的对方场上的卡破坏。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(59843383,0))  --"回收不死族同调怪兽"
	e1:SetCategory(CATEGORY_TOEXTRA+CATEGORY_DESTROY)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetTarget(c59843383.tdtg)
	e1:SetOperation(c59843383.tdop)
	c:RegisterEffect(e1)
	-- ②：自己场上的不死族怪兽被战斗·效果破坏的场合，可以作为代替把自己墓地1只「不知火」怪兽除外。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_CONTINUOUS+EFFECT_TYPE_FIELD)
	e2:SetCode(EFFECT_DESTROY_REPLACE)
	e2:SetRange(LOCATION_MZONE)
	e2:SetTarget(c59843383.reptg)
	e2:SetValue(c59843383.repval)
	c:RegisterEffect(e2)
end
-- ①效果的过滤函数：筛选位于墓地或表侧表示除外区、且可返回卡组的不死族同调怪兽
function c59843383.tdfilter(c)
	return (c:IsLocation(LOCATION_GRAVE) or c:IsFaceup()) and c:IsType(TYPE_SYNCHRO) and c:IsRace(RACE_ZOMBIE) and c:IsAbleToDeck()
end
-- ①效果的Target函数：检查自己墓地和除外区至少有1只符合条件的不死族同调怪兽，并设置回额外卡组操作信息
function c59843383.tdtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前检查自己墓地或除外区是否存在符合条件的不死族同调怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(c59843383.tdfilter,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,nil) end
	-- 设置当前连锁的操作信息为将1张以上卡片从墓地或除外区返回额外卡组（CATEGORY_TOEXTRA）
	Duel.SetOperationInfo(0,CATEGORY_TOEXTRA,nil,1,tp,LOCATION_GRAVE+LOCATION_REMOVED)
end
-- ①效果的Operation函数：选墓地·除外区的不死族同调怪兽任意数量回额外卡组，再按实际回额外数量可选破坏对方场上的卡；【真实脚本缺陷/YGO384】混合区域非取对象结算漏用aux.NecroValleyFilter
function c59843383.tdop(e,tp,eg,ep,ev,re,r,rp)
	-- 【真实脚本缺陷/YGO384】在LOCATION_GRAVE+LOCATION_REMOVED混合区域做非取对象结算时，未使用aux.NecroValleyFilter(c59843383.tdfilter)过滤。因王家长眠之谷的disop仅在区域参数严格等于LOCATION_GRAVE时自动无效，此处会导致王家长眠之谷在场时仍能非法将墓地的不死族同调怪兽返回额外卡组；应改用aux.NecroValleyFilter包裹过滤函数（除外区卡片仍可正常返回）
	local g=Duel.GetMatchingGroup(c59843383.tdfilter,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,nil)
	if g:GetCount()==0 then return end
	-- 发送选择要返回额外卡组的卡的客户端提示消息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)  --"请选择要返回卡组的卡"
	local sg=g:Select(tp,1,g:GetCount(),nil)
	-- 将选中的不死族同调怪兽以效果返回额外卡组
	Duel.SendtoDeck(sg,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
	-- 统计上一操作实际进入额外卡组（LOCATION_EXTRA）的卡片数量
	local ct=Duel.GetOperatedGroup():FilterCount(Card.IsLocation,nil,LOCATION_EXTRA)
	-- 获取对方场上的全部卡片组
	local dg=Duel.GetMatchingGroup(nil,tp,0,LOCATION_ONFIELD,nil)
	-- 若有怪兽成功返回额外卡组、对方场上的卡数量不少于返回数量，则询问玩家是否破坏对方场上的卡
	if ct>0 and dg:GetCount()>=ct and Duel.SelectYesNo(tp,aux.Stringid(59843383,1)) then  --"是否选对方场上的卡破坏？"
		-- 插入中断处理，使返回额外卡组与后续破坏视为不同时处理
		Duel.BreakEffect()
		-- 发送选择要破坏的卡的客户端提示消息
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
		local sg2=dg:Select(tp,ct,ct,nil)
		-- 将玩家选中的ct张对方场上的卡以效果破坏
		Duel.Destroy(sg2,REASON_EFFECT)
	end
end
-- ②代破效果的过滤函数：筛选自己场上表侧表示、因战斗或效果即将被破坏（且尚未被代破）的不死族怪兽
function c59843383.repfilter(c,tp)
	return c:IsFaceup() and c:IsControler(tp) and c:IsLocation(LOCATION_MZONE) and c:IsRace(RACE_ZOMBIE) and c:IsReason(REASON_BATTLE+REASON_EFFECT) and not c:IsReason(REASON_REPLACE)
end
-- ②代破效果的代价过滤函数：筛选自己墓地中可被除外的「不知火」（0xd9）怪兽
function c59843383.rmfilter(c)
	return c:IsSetCard(0xd9) and c:IsType(TYPE_MONSTER) and c:IsAbleToRemove()
end
-- ②代破效果的Target函数：检查受破坏卡片组中存在符合条件的己方不死族怪兽，且自己墓地有可除外的「不知火」怪兽
function c59843383.reptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return eg:IsExists(c59843383.repfilter,1,nil,tp)
		-- 检查自己墓地是否存在至少1只可被除外的「不知火」怪兽
		and Duel.IsExistingMatchingCard(c59843383.rmfilter,tp,LOCATION_GRAVE,0,1,nil) end
	-- 询问控制者是否适用「炎神-不知火」的代替破坏效果
	if Duel.SelectEffectYesNo(tp,e:GetHandler(),96) then
		-- 发送选择要除外的卡的客户端提示消息
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
		-- 从自己墓地选择1只「不知火」怪兽用于除外代破
		local g=Duel.SelectMatchingCard(tp,c59843383.rmfilter,tp,LOCATION_GRAVE,0,1,1,nil)
		-- 将该「不知火」怪兽表侧除外作为代替破坏（REASON_EFFECT+REASON_REPLACE）
		Duel.Remove(g,POS_FACEUP,REASON_EFFECT+REASON_REPLACE)
		return true
	end
	return false
end
-- ②代破效果的Value函数：判定传入的卡片c是否属于本效果可代替破坏的范围
function c59843383.repval(e,c)
	return c59843383.repfilter(c,e:GetHandlerPlayer())
end
