--U.A.ファンタジスタ
-- 效果：
-- 「超级运动员 九号半球员」的①的方法的特殊召唤1回合只能有1次，②的效果1回合只能使用1次。
-- ①：这张卡可以让「超级运动员 九号半球员」以外的自己场上1只「超级运动员」怪兽回到手卡，从手卡特殊召唤。
-- ②：以这张卡以外的自己场上1只「超级运动员」怪兽为对象才能发动。那只表侧表示怪兽回到手卡，那之后把和那只怪兽卡名不同的1只「超级运动员」怪兽从手卡特殊召唤。这个效果在对方回合也能发动。
function c72491806.initial_effect(c)
	-- ①：这张卡可以让「超级运动员 九号半球员」以外的自己场上1只「超级运动员」怪兽回到手卡，从手卡特殊召唤。（1回合只能有1次）
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_SPSUMMON_PROC)
	e1:SetProperty(EFFECT_FLAG_UNCOPYABLE)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,72491806+EFFECT_COUNT_CODE_OATH)
	e1:SetCondition(c72491806.spcon)
	e1:SetTarget(c72491806.sptg)
	e1:SetOperation(c72491806.spop)
	c:RegisterEffect(e1)
	-- ②：以这张卡以外的自己场上1只「超级运动员」怪兽为对象才能发动。那只表侧表示怪兽回到手卡，那之后把和那只怪兽卡名不同的1只「超级运动员」怪兽从手卡特殊召唤。这个效果在对方回合也能发动。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(72491806,0))  --"返回手卡"
	e2:SetCategory(CATEGORY_TOHAND+CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,72491807)
	e2:SetTarget(c72491806.tstg)
	e2:SetOperation(c72491806.tsop)
	c:RegisterEffect(e2)
end
-- 特殊召唤手续的过滤函数：筛选自己场上除「超级运动员 九号半球员」外表侧表示、可作为代价返回手卡的「超级运动员」怪兽，且返回后怪兽区有空位
function c72491806.spfilter(c,tp)
	return c:IsFaceup() and c:IsSetCard(0xb2) and not c:IsCode(72491806) and c:IsAbleToHandAsCost()
		-- 检查将该怪兽c离开场上后自己tp是否至少有1个可用的怪兽区格子
		and Duel.GetMZoneCount(tp,c)>0
end
-- 特殊召唤手续的Condition函数：检查手卡的这张卡是否满足特殊召唤条件（自己场上有合法的可弹回怪兽）
function c72491806.spcon(e,c)
	if c==nil then return true end
	local tp=c:GetControler()
	-- 检查自己怪兽区域是否存在至少1只符合spfilter的「超级运动员」怪兽
	return Duel.IsExistingMatchingCard(c72491806.spfilter,tp,LOCATION_MZONE,0,1,nil,tp)
end
-- 特殊召唤手续的Target函数：让己方选择1只作为代价弹回手卡的「超级运动员」怪兽并存入LabelObject（允许取消）
function c72491806.sptg(e,tp,eg,ep,ev,re,r,rp,chk,c)
	-- 获取自己怪兽区域中所有符合spfilter的「超级运动员」怪兽集合g
	local g=Duel.GetMatchingGroup(c72491806.spfilter,tp,LOCATION_MZONE,0,nil,tp)
	-- 向己方发送提示消息：请选择要返回手牌的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RTOHAND)  --"请选择要返回手牌的卡"
	local tc=g:SelectUnselect(nil,tp,false,true,1,1)
	if tc then
		e:SetLabelObject(tc)
		return true
	else return false end
end
-- 特殊召唤手续的Operation函数：将之前选定的代价怪兽返回手卡
function c72491806.spop(e,tp,eg,ep,ev,re,r,rp,c)
	local g=e:GetLabelObject()
	-- 以特殊召唤代价原因(REASON_SPSUMMON)将选定的怪兽g返回持有者手卡
	Duel.SendtoHand(g,nil,REASON_SPSUMMON)
end
-- 效果②的对象过滤函数：筛选自己场上表侧表示、可返回手卡的「超级运动员」怪兽，确认其回手后有空位且手卡有与之卡名不同的可特召「超级运动员」怪兽
function c72491806.thfilter(c,e,tp,ft)
	return c:IsFaceup() and c:IsSetCard(0xb2) and c:IsAbleToHand() and (ft>0 or c:GetSequence()<5)
		-- 检查自己手卡中是否存在至少1只符合spfilter2（卡名与c不同且可特召）的「超级运动员」怪兽
		and Duel.IsExistingMatchingCard(c72491806.spfilter2,tp,LOCATION_HAND,0,1,nil,e,tp,c:GetCode())
end
-- 效果②的特殊召唤过滤函数：筛选卡名不等于code且可被特殊召唤的「超级运动员」怪兽
function c72491806.spfilter2(c,e,tp,code)
	return c:IsSetCard(0xb2) and not c:IsCode(code) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 效果②的Target函数：获取可用怪兽区数ft，检查并选择自身以外的1只合法「超级运动员」怪兽为对象，并登记回手与特召操作信息（【真实缺陷】第60行chkc缺少排除自身）
function c72491806.tstg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 获取自己当前可用的主要怪兽区域空位数ft
	local ft=Duel.GetLocationCount(tp,LOCATION_MZONE)
	-- 【真实脚本缺陷/YGO304】对象转移校验if chkc then缺少排除自身条件（chkc~=e:GetHandler()），与卡文「以这张卡以外的自己场上1只『超级运动员』怪兽为对象」及同函数第61/63行排除e:GetHandler()不一致。影响：暗迁士等转移效果对象的卡片可能将该效果的对象非法转移至本卡自身。修复思路：在if chkc then条件中增加chkc~=e:GetHandler() and。
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and c72491806.thfilter(chkc,e,tp,ft) end
	-- 发动前检查ft>-1（即便无空格，弹回主要怪兽区怪兽也可腾出格子），且场上存在除本卡自身外至少1只满足thfilter的怪兽
	if chk==0 then return ft>-1 and Duel.IsExistingTarget(c72491806.thfilter,tp,LOCATION_MZONE,0,1,e:GetHandler(),e,tp,ft) end
	-- 向己方发送提示消息：请选择要返回手牌的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RTOHAND)  --"请选择要返回手牌的卡"
	-- 让己方选择除本卡自身外1只符合thfilter的「超级运动员」怪兽作为对象
	local g=Duel.SelectTarget(tp,c72491806.thfilter,tp,LOCATION_MZONE,0,1,1,e:GetHandler(),e,tp,ft)
	-- 设置当前连锁的返回手卡操作信息：目标为对象怪兽g，数量1
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,g,1,0,0)
	-- 设置当前连锁的特殊召唤操作信息：预计从自己手卡特殊召唤1只怪兽
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND)
end
-- 效果②的Operation函数：将对象怪兽返回手卡，若成功且有怪兽区空位，再从手卡选1只与之卡名不同的「超级运动员」怪兽特殊召唤
function c72491806.tsop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁指定的目标怪兽tc
	local tc=Duel.GetFirstTarget()
	-- 若tc仍与效果相关联且为表侧表示，则以效果原因将其返回手卡并确认回手成功
	if tc:IsRelateToEffect(e) and tc:IsFaceup() and Duel.SendtoHand(tc,nil,REASON_EFFECT)~=0 then
		-- 检查自己主要怪兽区域是否还有可用空位，若无则结束后续处理
		if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
		-- 向己方发送提示消息：请选择要特殊召唤的卡
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		-- 从自己手卡选择1只符合spfilter2（与tc卡名不同的「超级运动员」）的怪兽
		local sg=Duel.SelectMatchingCard(tp,c72491806.spfilter2,tp,LOCATION_HAND,0,1,1,nil,e,tp,tc:GetCode())
		if sg:GetCount()>0 then
			-- 中断当前效果处理，使后续特殊召唤与前述返回手卡视为不同时处理（符合「那之后」文本）
			Duel.BreakEffect()
			-- 将选中的怪兽以表侧表示特殊召唤到自己场上
			Duel.SpecialSummon(sg,0,tp,tp,false,false,POS_FACEUP)
		end
	end
end
