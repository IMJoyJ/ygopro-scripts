--真竜皇アグニマズドV
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：这张卡在手卡存在的场合才能发动。这张卡以外的自己的手卡·场上（表侧表示）的包含炎属性怪兽的2只怪兽破坏，这张卡特殊召唤，把2只炎属性怪兽破坏的场合，可以从对方的场上·墓地把1只怪兽除外。
-- ②：这张卡被效果破坏的场合才能发动。从自己墓地把1只炎属性以外的幻龙族怪兽加入手卡。
function c96746083.initial_effect(c)
	-- 这个卡名的①②的效果1回合各能使用1次。①：这张卡在手卡存在的场合才能发动。这张卡以外的自己的手卡·场上（表侧表示）的包含炎属性怪兽的2只怪兽破坏，这张卡特殊召唤，把2只炎属性怪兽破坏的场合，可以从对方的场上·墓地把1只怪兽除外。【注：e1 的 SetCategory 漏标了 CATEGORY_REMOVE】
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_DESTROY+CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,96746083)
	e1:SetTarget(c96746083.sptg)
	e1:SetOperation(c96746083.spop)
	c:RegisterEffect(e1)
	-- 这个卡名的①②的效果1回合各能使用1次。②：这张卡被效果破坏的场合才能发动。从自己墓地把1只炎属性以外的幻龙族怪兽加入手卡。
	local e2=Effect.CreateEffect(c)
	e2:SetCategory(CATEGORY_TOHAND)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCode(EVENT_DESTROYED)
	e2:SetCountLimit(1,96746084)
	e2:SetCondition(c96746083.thcon)
	e2:SetTarget(c96746083.thtg)
	e2:SetOperation(c96746083.thop)
	c:RegisterEffect(e2)
end
-- 过滤函数：筛选手卡中的怪兽或场上表侧表示的怪兽作为可破坏候选
function c96746083.desfilter(c)
	return c:IsType(TYPE_MONSTER) and (c:IsLocation(LOCATION_HAND) or c:IsFaceup())
end
-- 过滤函数：筛选自己主要怪兽区（序号<5）的表侧表示怪兽，用于在额外怪兽区占用导致位置不足时腾出空格
function c96746083.desfilter2(c)
	return c:IsFaceup() and c:GetSequence()<5
end
-- 过滤函数：筛选控制者 tp 自己主要怪兽区（序号<5）的怪兽，确保破坏后有空格特殊召唤自身
function c96746083.mzfilter(c,tp)
	return c:IsControler(tp) and c:IsLocation(LOCATION_MZONE) and c:GetSequence()<5
end
-- 效果①的目标函数：结合自己怪兽区空格数及是否受「真龙皇 法·王·兽」（88581108）效果影响，收集可破坏的怪兽组并校验发动条件
function c96746083.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	-- 获取自己主要怪兽区域的当前可用空格数
	local ft=Duel.GetLocationCount(tp,LOCATION_MZONE)
	local g=nil
	if ft>-1 then
		local loc=0
		-- 检查自己是否受到「真龙皇 法·王·兽」（88581108）②效果影响；若受影响则对方场上怪兽也可作为破坏候选
		if Duel.IsPlayerAffectedByEffect(tp,88581108) then loc=LOCATION_MZONE end
		-- 空格数大于-1时，从自己手卡·怪兽区（及受法王兽影响时的对方怪兽区）获取除外自身后满足条件的怪兽组
		g=Duel.GetMatchingGroup(c96746083.desfilter,tp,LOCATION_MZONE+LOCATION_HAND,loc,c)
	else
		-- 空格数小于等于-1时，仅从自己主要怪兽区获取表侧表示怪兽（确保腾出格子）
		g=Duel.GetMatchingGroup(c96746083.desfilter2,tp,LOCATION_MZONE,0,c)
	end
	if chk==0 then return ft>-2 and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
		and g:GetCount()>=2 and g:IsExists(Card.IsAttribute,1,nil,ATTRIBUTE_FIRE)
		and (ft~=0 or g:IsExists(c96746083.mzfilter,1,nil,tp)) end
	-- 登记效果破坏2只怪兽的操作信息
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,nil,2,tp,LOCATION_MZONE)
	-- 登记特殊召唤这张卡的操作信息
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
end
-- 过滤函数：筛选对方场上·墓地中可被除外的怪兽
function c96746083.rmfilter(c)
	return c:IsType(TYPE_MONSTER) and c:IsAbleToRemove()
end
-- 效果①的处理函数：选出包含至少1只炎属性且满足格子要求的2只怪兽破坏，成功后特殊召唤自身；若破坏的两只均为炎属性则可选除外对方场上·墓地1只怪兽
function c96746083.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取自己主要怪兽区域的当前可用空格数
	local ft=Duel.GetLocationCount(tp,LOCATION_MZONE)
	local g=nil
	if ft>-1 then
		local loc=0
		-- 检查自己是否受到「真龙皇 法·王·兽」（88581108）②效果影响以决定是否将对方怪兽区纳入候选
		if Duel.IsPlayerAffectedByEffect(tp,88581108) then loc=LOCATION_MZONE end
		-- 空格数大于-1时，获取当前可破坏的怪兽候选组（排除自身）
		g=Duel.GetMatchingGroup(c96746083.desfilter,tp,LOCATION_MZONE+LOCATION_HAND,loc,c)
	else
		-- 空格数小于等于-1时，仅从自己主要怪兽区获取表侧表示怪兽
		g=Duel.GetMatchingGroup(c96746083.desfilter2,tp,LOCATION_MZONE,0,c)
	end
	if g:GetCount()<2 or not g:IsExists(Card.IsAttribute,1,nil,ATTRIBUTE_FIRE) then return end
	local g1=nil
	-- 向控制者发送选择提示：“请选择要破坏的卡”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	if ft==0 then
		g1=g:FilterSelect(tp,c96746083.mzfilter,1,1,nil,tp)
	else
		g1=g:Select(tp,1,1,nil)
	end
	-- 向控制者发送选择提示：“请选择要破坏的卡”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	if g1:GetFirst():IsAttribute(ATTRIBUTE_FIRE) then
		local g2=g:Select(tp,1,1,g1:GetFirst())
		g1:Merge(g2)
	else
		local g2=g:FilterSelect(tp,Card.IsAttribute,1,1,g1:GetFirst(),ATTRIBUTE_FIRE)
		g1:Merge(g2)
	end
	local rm=g1:IsExists(Card.IsAttribute,2,nil,ATTRIBUTE_FIRE)
	-- 将选中的2只怪兽作为效果破坏，并判断是否成功破坏了2只
	if Duel.Destroy(g1,REASON_EFFECT)==2 then
		if not c:IsRelateToEffect(e) then return end
		-- 将这张卡从手卡特殊召唤到自己场上表侧表示；若特殊召唤失败则终止后续处理
		if Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)==0 then
			return
		end
		-- 获取对方怪兽区域与墓地中所有可被除外的怪兽组
		local rg=Duel.GetMatchingGroup(c96746083.rmfilter,tp,0,LOCATION_MZONE+LOCATION_GRAVE,nil)
		-- 若之前破坏的2只怪兽均为炎属性且对方存在可除外怪兽，则询问玩家是否除外其中1只
		if rm and rg:GetCount()>0 and Duel.SelectYesNo(tp,aux.Stringid(96746083,0)) then  --"是否选怪兽除外？"
			-- 向控制者发送选择提示：“请选择要除外的卡”
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
			local tg=rg:Select(tp,1,1,nil)
			-- 为选中的对方怪兽显示被选择提示动画
			Duel.HintSelection(tg)
			-- 【缺陷提示 YGO402】将选中的对方怪兽表侧除外；但效果 e1 的 SetCategory 仅设置了 CATEGORY_DESTROY+CATEGORY_SPECIAL_SUMMON，漏标了 CATEGORY_REMOVE。由于①效果处理时包含可选的除外处理，依赖 IsHasCategory(CATEGORY_REMOVE) 判定效果分类的相关检查将无法识别 e1 带有除外效果，建议将 e1:SetCategory 补充为 CATEGORY_DESTROY+CATEGORY_SPECIAL_SUMMON+CATEGORY_REMOVE。
			Duel.Remove(tg,POS_FACEUP,REASON_EFFECT)
		end
	end
end
-- 效果②的发动条件函数：检查这张卡是否因效果而被破坏
function c96746083.thcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsReason(REASON_EFFECT)
end
-- 过滤函数：筛选炎属性以外且种族为幻龙族、可加入手卡的怪兽
function c96746083.thfilter(c)
	return c:IsNonAttribute(ATTRIBUTE_FIRE) and c:IsRace(RACE_WYRM) and c:IsAbleToHand()
end
-- 效果②的目标函数：检查自己墓地是否存在符合条件的怪兽并登记加入手卡的操作信息
function c96746083.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动校验：检查自己墓地是否存在至少1只可加入手卡的炎属性以外的幻龙族怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(c96746083.thfilter,tp,LOCATION_GRAVE,0,1,nil) end
	-- 登记从自己墓地将1张卡加入手卡的操作信息
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_GRAVE)
end
-- 效果②的处理函数：从自己墓地选择1只炎属性以外的幻龙族怪兽加入手卡并向对方确认
function c96746083.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 向控制者发送选择提示：“请选择要加入手牌的卡”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 让玩家从自己墓地选择1只可加入手卡的炎属性以外的幻龙族怪兽
	local g=Duel.SelectMatchingCard(tp,c96746083.thfilter,tp,LOCATION_GRAVE,0,1,1,nil)
	if g:GetCount()>0 then
		-- 将选中的怪兽作为效果加入手卡
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		-- 向对方玩家展示刚加入手卡的怪兽以供确认
		Duel.ConfirmCards(1-tp,g)
	end
end
