--コンタクト
-- 效果：
-- 把自己场上名字带有「茧状体」的怪兽全部送去墓地，那些卡记述的1只怪兽从手卡·卡组特殊召唤。
function c16616620.initial_effect(c)
	-- 把自己场上名字带有「茧状体」的怪兽全部送去墓地，那些卡记述的1只怪兽从手卡·卡组特殊召唤。【缺陷】e1:SetCategory仅设了CATEGORY_SPECIAL_SUMMON，漏写了CATEGORY_TOGRAVE（且target未设CATEGORY_TOGRAVE的OperationInfo），与第30行实际执行的Duel.SendtoGrave(g,REASON_EFFECT)不一致，会导致按分类检测送墓效果的判定漏判
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetTarget(c16616620.target)
	e1:SetOperation(c16616620.activate)
	c:RegisterEffect(e1)
end
-- 发动检查用筛选器：判定自己场上表侧表示「茧状体」怪兽是否存在对应可从手卡·卡组特召的「新空间侠」怪兽
function c16616620.filter1(c,e,tp)
	-- 检查怪兽表侧表示且属于「茧状体」字段，并且手卡或卡组存在被其卡文记述且可特召的「新空间侠」怪兽
	return c:IsFaceup() and c:IsSetCard(0x1e) and Duel.IsExistingMatchingCard(c16616620.filter2,tp,LOCATION_HAND+LOCATION_DECK,0,1,nil,c,e,tp)
end
-- 特殊召唤目标筛选器：判定卡是否为「新空间侠」怪兽、卡名被源怪兽卡文记述且可被特殊召唤（注意此处nocheck参数为true，与第41行Duel.SpecialSummon传入的false不一致）
function c16616620.filter2(c,mc,e,tp)
	-- 校验「新空间侠」字段、是否被mc卡文记述以及可否特召（nocheck=true与第41行nocheck=false不一致，存在语义隐患）
	return c:IsSetCard(0x1f) and aux.IsCodeListed(mc,c:GetCode()) and c:IsCanBeSpecialSummoned(e,0,tp,true,false)
end
-- 发动目标函数：检查自己怪兽区在腾出空位后有位置且场上存在满足filter1的「茧状体」怪兽
function c16616620.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查主怪兽区空位数大于-1（即只要场上至少有1只待送墓的怪兽就能腾出格子）
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>-1
		-- 检查自己怪兽区是否存在至少1只满足filter1的「茧状体」怪兽
		and Duel.IsExistingMatchingCard(c16616620.filter1,tp,LOCATION_MZONE,0,1,nil,e,tp) end
	-- 设置本次连锁从手卡·卡组特殊召唤1只怪兽的操作信息（未同时设置CATEGORY_TOGRAVE操作信息）
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND+LOCATION_DECK)
end
-- 处理时筛选器：判定自己场上所有表侧表示的「茧状体」怪兽
function c16616620.filter3(c)
	return c:IsFaceup() and c:IsSetCard(0x1e)
end
-- 效果处理：获取自己场上所有表侧「茧状体」怪兽并全部以效果原因送去墓地，再从手卡·卡组收集它们记述的「新空间侠」怪兽并选1只表侧特殊召唤
function c16616620.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 获取自己怪兽区所有表侧表示的「茧状体」怪兽组
	local g=Duel.GetMatchingGroup(c16616620.filter3,tp,LOCATION_MZONE,0,nil)
	if g:GetCount()==0 then return end
	-- 将全部选出的「茧状体」怪兽以效果原因送去墓地。【缺陷】e1:SetCategory未包含CATEGORY_TOGRAVE（仅写了CATEGORY_SPECIAL_SUMMON），此处非代价而是效果送墓，属于漏标分类
	Duel.SendtoGrave(g,REASON_EFFECT)
	local sg=Group.CreateGroup()
	local tc=g:GetFirst()
	while tc do
		-- 从手卡·卡组检索与当前遍历到的「茧状体」怪兽记述相符的可特召「新空间侠」怪兽组
		local tg=Duel.GetMatchingGroup(c16616620.filter2,tp,LOCATION_HAND+LOCATION_DECK,0,nil,tc,e,tp)
		sg:Merge(tg)
		tc=g:GetNext()
	end
	if sg:GetCount()>0 then
		-- 向玩家发送提示消息：请选择要特殊召唤的卡
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		local spg=sg:Select(tp,1,1,nil)
		-- 让玩家选择的1只「新空间侠」怪兽以表侧表示特殊召唤到自己场上（此处nocheck=false，与filter2中IsCanBeSpecialSummoned的nocheck=true不一致）
		Duel.SpecialSummon(spg,0,tp,tp,false,false,POS_FACEUP)
	end
end
