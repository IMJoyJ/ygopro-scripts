--選ばれし者
-- 效果：
-- 选1张自己的手卡的怪兽卡和怪兽以外的种类2张卡。对方在这之中随机选1张，如果选中怪兽卡的场合场上特殊召唤，其他的2张卡送去墓地。选不中的话，全部送去墓地。
function c21888494.initial_effect(c)
	-- 选1张自己的手卡的怪兽卡和怪兽以外的种类2张卡。对方在这之中随机选1张，如果选中怪兽卡的场合场上特殊召唤，其他的2张卡送去墓地。选不中的话，全部送去墓地。（注：e1:SetCategory漏写CATEGORY_TOGRAVE，详见id 16）
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetTarget(c21888494.target)
	e1:SetOperation(c21888494.activate)
	c:RegisterEffect(e1)
end
-- 定义特殊召唤过滤函数spfilter：检查手卡的卡是否能通过本效果正常特殊召唤
function c21888494.spfilter(c,e,tp)
	return c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 定义发动效果的发动条件检查函数target：确认有空余怪兽区且手卡除本卡外至少有2张魔法·陷阱卡和1只可特召怪兽
function c21888494.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己场上是否至少有1个可用怪兽区
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查自己手卡中除正在发动的本卡外是否至少有2张魔法·陷阱卡
		and Duel.IsExistingMatchingCard(Card.IsType,tp,LOCATION_HAND,0,2,e:GetHandler(),TYPE_SPELL+TYPE_TRAP)
		-- 检查自己手卡中是否至少有1只满足spfilter的可特殊召唤怪兽
		and Duel.IsExistingMatchingCard(c21888494.spfilter,tp,LOCATION_HAND,0,1,nil,e,tp) end
end
-- 定义发动效果的处理函数activate：从手卡选1只可特召怪兽和2张魔法·陷阱卡展示给对方，洗切手卡后由对方选1张，选中怪兽则特召它并送其余2张去墓地，否则3张全部送去墓地
function c21888494.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 处理时若自己怪兽区已无空位，则直接结束处理
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 获取自己手卡中满足spfilter的可特殊召唤怪兽组g1
	local g1=Duel.GetMatchingGroup(c21888494.spfilter,tp,LOCATION_HAND,0,nil,e,tp)
	-- 获取自己手卡中全部魔法·陷阱卡组g2
	local g2=Duel.GetMatchingGroup(Card.IsType,tp,LOCATION_HAND,0,nil,TYPE_SPELL+TYPE_TRAP)
	if g1:GetCount()==0 or g2:GetCount()<2 then return end
	-- 向发动玩家发送选择提示信息「请选择一张怪兽卡」
	Duel.Hint(HINT_SELECTMSG,tp,aux.Stringid(21888494,0))  --"请选择一张怪兽卡"
	local sg1=g1:Select(tp,1,1,nil)
	local sc=sg1:GetFirst()
	-- 向发动玩家发送选择提示信息「请选择怪兽卡以外的两张卡」
	Duel.Hint(HINT_SELECTMSG,tp,aux.Stringid(21888494,1))  --"请选择怪兽卡以外的两张卡"
	local sg2=g2:Select(tp,2,2,nil)
	sg1:Merge(sg2)
	-- 将选出的3张卡展示给对方确认
	Duel.ConfirmCards(1-tp,sg1)
	-- 手动洗切发动玩家的手卡
	Duel.ShuffleHand(tp)
	local rg=sg1:Select(1-tp,1,1,nil)
	local tc=rg:GetFirst()
	if tc:IsCanBeSpecialSummoned(e,0,tp,false,false) then
		-- 若对方选中的是怪兽卡，则将其表侧表示特殊召唤到自己场上
		Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)
		-- 【真实脚本缺陷 YGO402】将其余2张非怪兽卡以效果原因送去墓地；无论对方是否选中怪兽，本效果处理时都必然将卡（2张或全部3张）送去墓地，但e1:SetCategory(CATEGORY_SPECIAL_SUMMON)漏写了CATEGORY_TOGRAVE，会影响IsHasCategory(CATEGORY_TOGRAVE)等分类检测；应补充+CATEGORY_TOGRAVE
		Duel.SendtoGrave(sg2,REASON_EFFECT)
	else
		-- 若对方未选中可特殊召唤的怪兽卡，则将选出的3张卡全部以效果原因送去墓地
		Duel.SendtoGrave(sg1,REASON_EFFECT)
	end
end
