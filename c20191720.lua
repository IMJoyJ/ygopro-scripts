--剛鬼ムーンサルト
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：把手卡的这张卡给对方观看，以「刚鬼 月面坠击兔」以外的自己场上1只「刚鬼」怪兽为对象才能发动。这张卡从手卡特殊召唤，作为对象的怪兽回到持有者手卡。
-- ②：以自己墓地1只「刚鬼」连接怪兽为对象才能发动。那只怪兽回到额外卡组。那之后，可以从自己墓地选1只「刚鬼」怪兽加入手卡。
function c20191720.initial_effect(c)
	-- ①：把手卡的这张卡给对方观看，以「刚鬼 月面坠击兔」以外的自己场上1只「刚鬼」怪兽为对象才能发动。这张卡从手卡特殊召唤，作为对象的怪兽回到持有者手卡。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(20191720,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_TOHAND)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,20191720)
	e1:SetCost(c20191720.spcost)
	e1:SetTarget(c20191720.sptg)
	e1:SetOperation(c20191720.spop)
	c:RegisterEffect(e1)
	-- ②：以自己墓地1只「刚鬼」连接怪兽为对象才能发动。那只怪兽回到额外卡组。那之后，可以从自己墓地选1只「刚鬼」怪兽加入手卡。（缺陷：e2:SetCategory 仅设为 CATEGORY_TOEXTRA，漏掉了可选后续处理对应的 CATEGORY_TOHAND）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(20191720,1))
	e2:SetCategory(CATEGORY_TOEXTRA)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,20191721)
	e2:SetTarget(c20191720.tdtg)
	e2:SetOperation(c20191720.tdop)
	c:RegisterEffect(e2)
end
-- ①效果发动代价检查：确认手卡中的这张卡尚未处于公开状态
function c20191720.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return not e:GetHandler():IsPublic() end
end
-- 过滤条件：筛选卡名不为「刚鬼 月面坠击兔」、表侧表示、可返回手卡的「刚鬼」怪兽
function c20191720.spfilter(c)
	return c:IsSetCard(0xfc) and c:IsFaceup() and c:IsAbleToHand() and not c:IsCode(20191720)
end
-- ①效果目标与合法性检查：确认自身可特召、自己怪兽区有空位且场上存在合法对象
function c20191720.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_MZONE) and c20191720.spfilter(chkc) end
	local c=e:GetHandler()
	if chk==0 then return c:IsCanBeSpecialSummoned(e,0,tp,false,false)
		-- 检查自己主要怪兽区是否存在可用空位
		and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查自己场上是否存在符合条件且可成为对象的「刚鬼」怪兽
		and Duel.IsExistingTarget(c20191720.spfilter,tp,LOCATION_MZONE,0,1,nil) end
	-- 提示发动玩家选择要返回手卡的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RTOHAND)  --"请选择要返回手牌的卡"
	-- 让发动玩家选择自己场上1只符合条件的「刚鬼」怪兽作为对象
	local g=Duel.SelectTarget(tp,c20191720.spfilter,tp,LOCATION_MZONE,0,1,1,nil)
	-- 设置操作信息：预计将对象怪兽返回手卡
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,g,1,0,0)
	-- 设置操作信息：预计从手卡特殊召唤这张卡
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
end
-- ①效果处理：先将这张卡从手卡表侧表示特殊召唤，成功后将对象怪兽返回持有者手卡
function c20191720.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	-- 将这张卡从手卡表侧表示特殊召唤到自己场上，并确认特殊召唤成功
	if Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)~=0 then
		-- 获取当前连锁的对象怪兽
		local tc=Duel.GetFirstTarget()
		if tc:IsRelateToEffect(e) then
			-- 将对象怪兽以效果原因返回持有者手卡
			Duel.SendtoHand(tc,nil,REASON_EFFECT)
		end
	end
end
-- 过滤条件：筛选可回到额外卡组的「刚鬼」连接怪兽
function c20191720.tdfilter(c)
	return c:IsSetCard(0xfc) and c:IsType(TYPE_LINK) and c:IsAbleToExtra()
end
-- ②效果目标与合法性检查：确认自己墓地存在合法对象，选取1只「刚鬼」连接怪兽并设置操作信息
function c20191720.tdtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and c20191720.tdfilter(chkc) end
	-- 检查自己墓地是否存在可成为对象并回到额外卡组的「刚鬼」连接怪兽
	if chk==0 then return Duel.IsExistingTarget(c20191720.tdfilter,tp,LOCATION_GRAVE,0,1,nil) end
	-- 提示发动玩家选择要返回额外卡组的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)  --"请选择要返回卡组的卡"
	-- 让发动玩家从自己墓地选择1只符合条件的「刚鬼」连接怪兽作为对象
	local g=Duel.SelectTarget(tp,c20191720.tdfilter,tp,LOCATION_GRAVE,0,1,1,nil)
	-- 设置操作信息：预计将对象怪兽返回额外卡组（注：此处的 Category 使用了 CATEGORY_TODECK，与 e2:SetCategory 的 CATEGORY_TOEXTRA 也不完全一致）
	Duel.SetOperationInfo(0,CATEGORY_TODECK,g,1,0,0)
end
-- 过滤条件：筛选可加入手卡的「刚鬼」怪兽
function c20191720.thfilter(c)
	return c:IsSetCard(0xfc) and c:IsType(TYPE_MONSTER) and c:IsAbleToHand()
end
-- ②效果处理：将对象连接怪兽返回额外卡组，若成功且仍在额外卡组，则可从自己墓地选1只「刚鬼」怪兽加入手卡
function c20191720.tdop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁的对象怪兽
	local tc=Duel.GetFirstTarget()
	-- 将对象怪兽以效果原因送回额外卡组，并确认成功回到额外卡组
	if tc:IsRelateToEffect(e) and Duel.SendtoDeck(tc,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)~=0 and tc:IsLocation(LOCATION_EXTRA) then
		-- 获取自己墓地中所有符合条件且不受「王家长眠之谷」影响的「刚鬼」怪兽
		local g=Duel.GetMatchingGroup(aux.NecroValleyFilter(c20191720.thfilter),tp,LOCATION_GRAVE,0,nil)
		-- 若墓地存在可选怪兽，询问发动玩家是否从自己墓地选1只「刚鬼」怪兽加入手卡
		if g:GetCount()>0 and Duel.SelectYesNo(tp,aux.Stringid(20191720,2)) then  --"是否从自己墓地选1只「刚鬼」怪兽加入手卡？"
			-- 中断当前效果处理，使后续加手操作与前面的回额外操作视为不同时处理
			Duel.BreakEffect()
			-- 提示发动玩家选择要加入手卡的卡
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
			local sg=g:Select(tp,1,1,nil)
			-- 【真实脚本缺陷/YGO402】此处调用 Duel.SendtoHand 执行卡文②的「那之后，可以从自己墓地选1只『刚鬼』怪兽加入手卡」处理，但 e2:SetCategory 仅设置为 CATEGORY_TOEXTRA，漏写了 CATEGORY_TOHAND；会影响依赖效果 Category 判断是否包含检索/回手的效果或 AI（应改为 CATEGORY_TOEXTRA+CATEGORY_TOHAND）
			Duel.SendtoHand(sg,nil,REASON_EFFECT)
			-- 将选中的「刚鬼」怪兽向对方公开确认
			Duel.ConfirmCards(1-tp,sg)
		end
	end
end
