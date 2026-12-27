--BK シャドー
-- 效果：
-- 自己的主要阶段时才能发动。把自己场上的名字带有「燃烧拳击手」的超量怪兽1个超量素材取除，这张卡从手卡特殊召唤。「燃烧拳击手 假想敌拳手」的效果1回合只能使用1次。
function c35537251.initial_effect(c)
	-- 自己的主要阶段时才能发动。把自己场上的名字带有「燃烧拳击手」的超量怪兽1个超量素材取除，这张卡从手卡特殊召唤。「燃烧拳击手 假想敌拳手」的效果1回合只能使用1次。（缺陷提示：e1 仅设置了 CATEGORY_SPECIAL_SUMMON，但 spop 中以效果方式调用 Duel.SendtoGrave 取除超量素材，建议补上 CATEGORY_TOGRAVE 以保持效果分类元数据一致。）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(35537251,0))  --"特殊召唤"
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,35537251)
	e1:SetTarget(c35537251.sptg)
	e1:SetOperation(c35537251.spop)
	c:RegisterEffect(e1)
end
-- 过滤函数：筛选表侧表示、卡名带有「燃烧拳击手」(0x1084)且为超量怪兽的卡片
function c35537251.cfilter(c)
	return c:IsFaceup() and c:IsSetCard(0x1084) and c:IsType(TYPE_XYZ)
end
-- 发动检测与目标设定函数：检查己方场上「燃烧拳击手」超量怪兽是否持有至少1个超量素材，以及己方怪兽区有空位且自身可被特殊召唤；发动时登记特殊召唤操作信息
function c35537251.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		local g=Group.CreateGroup()
		-- 获取己方怪兽区所有符合条件的「燃烧拳击手」超量怪兽卡片组
		local mg=Duel.GetMatchingGroup(c35537251.cfilter,tp,LOCATION_MZONE,0,nil)
		local tc=mg:GetFirst()
		while tc do
			g:Merge(tc:GetOverlayGroup())
			tc=mg:GetNext()
		end
		if g:GetCount()==0 then return false end
		-- 检查己方怪兽区是否至少有1个可用的空位用于特殊召唤这张卡
		return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
			and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false)
	end
	-- 登记当前连锁将要把这张卡特殊召唤的操作信息
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- 效果处理函数：重新收集己方「燃烧拳击手」超量怪兽的所有超量素材，让控制者选1个取除并送去墓地，若这张卡仍与效果关联则将其以表侧表示特殊召唤
function c35537251.spop(e,tp,eg,ep,ev,re,r,rp)
	local g=Group.CreateGroup()
	-- 重新获取己方怪兽区所有表侧表示的「燃烧拳击手」超量怪兽卡片组
	local mg=Duel.GetMatchingGroup(c35537251.cfilter,tp,LOCATION_MZONE,0,nil)
	local tc=mg:GetFirst()
	while tc do
		g:Merge(tc:GetOverlayGroup())
		tc=mg:GetNext()
	end
	if g:GetCount()==0 then return end
	-- 向自己发送选择提示：请选择要取除的超量素材
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVEXYZ)  --"请选择要取除的超量素材"
	local sg=g:Select(tp,1,1,nil)
	-- 将选中的1个超量素材以效果原因送去墓地（【静态诊断确认：真实元数据遗漏 / YGO402】此处通过 Duel.SendtoGrave(sg,REASON_EFFECT) 以效果方式取除并送墓，但 e1:SetCategory 仅声明了 CATEGORY_SPECIAL_SUMMON，漏掉 CATEGORY_TOGRAVE。一般实战影响较小，但会导致依赖 IsHasCategory(CATEGORY_TOGRAVE) 的效果判定或 AI 识别不准确，应改为 CATEGORY_SPECIAL_SUMMON+CATEGORY_TOGRAVE。）
	Duel.SendtoGrave(sg,REASON_EFFECT)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	-- 将这张卡从手卡以表侧表示特殊召唤到自己场上
	Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)
end
