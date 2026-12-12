--ハーピィ＆アマゾネス －羅刹の陣－
-- 效果：
-- 这个卡名的卡在1回合只能发动1张。
-- ①：以自己的墓地·除外状态的1只「鹰身」怪兽或「亚马逊」怪兽为对象才能发动。那只怪兽特殊召唤。那之后，可以从自己场上的「鹰身女郎」以及「亚马逊」怪兽数量对应的以下选1个适用。
-- ●1只以上：从卡组把1张「诱惑之镜壁」在自己的魔法与陷阱区域表侧表示放置。
-- ●2只以上：得到对方场上1只怪兽的控制权。
-- ●3只以上：对方场上的怪兽全部破坏。
local s,id,o=GetID()
-- 卡片初始化函数：声明记述卡名「鹰身女郎」「诱惑之镜壁」，并注册这张卡的发动效果
function s.initial_effect(c)
	-- 记录这张卡的卡名记述了「鹰身女郎」和「诱惑之镜壁」
	aux.AddCodeList(c,76812113,42443968)
	-- 这个卡名的卡在1回合只能发动1张。①：以自己的墓地·除外状态的1只「鹰身」怪兽或「亚马逊」怪兽为对象才能发动。那只怪兽特殊召唤。那之后，可以从自己场上的「鹰身女郎」以及「亚马逊」怪兽数量对应的以下选1个适用。 ●1只以上：从卡组把1张「诱惑之镜壁」在自己的魔法与陷阱区域表侧表示放置。 ●2只以上：得到对方场上1只怪兽的控制权。 ●3只以上：对方场上的怪兽全部破坏。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"发动"
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_CONTROL+CATEGORY_DESTROY)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCountLimit(1,id+EFFECT_COUNT_CODE_OATH)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
end
-- 过滤函数：判断卡片是否为表侧表示（或墓地）且为可被特殊召唤的「鹰身」怪兽或「亚马逊」怪兽
function s.spfilter(c,e,tp)
	return c:IsFaceupEx() and c:IsSetCard(0x64,0x4) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 发动目标检测与取对象处理：检查自己墓地和除外区中是否存在符合条件的对象，并选择1只作为发动对象
function s.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE+LOCATION_REMOVED) and chkc:IsControler(tp) and s.spfilter(chkc,e,tp) end
	-- 发动条件检查：确认自己主要怪兽区至少有1个空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 发动条件检查：确认自己墓地·除外状态存在至少1只符合条件的「鹰身」或「亚马逊」怪兽可作为对象
		and Duel.IsExistingTarget(s.spfilter,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,nil,e,tp) end
	-- 发送选择提示：提示控制者选择要特殊召唤的怪兽
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让控制者从自己墓地或除外状态中选取1只满足条件的「鹰身」或「亚马逊」怪兽作为效果对象
	local g=Duel.SelectTarget(tp,s.spfilter,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,1,nil,e,tp)
	-- 设置操作信息：宣告此效果将对所选对象怪兽执行特殊召唤
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
end
-- 过滤函数：判断卡片是否为自己场上表侧表示的「鹰身女郎」或「亚马逊」怪兽
function s.cfilter(c)
	return c:IsFaceup() and (c:IsCode(76812113) or c:IsSetCard(0x4) and c:IsType(TYPE_MONSTER))
end
-- 过滤函数：判断卡片是否为未被禁止使用的「诱惑之镜壁」
function s.setfilter(c)
	return c:IsCode(42443968) and not c:IsForbidden()
end
-- 过滤函数：判断怪兽是否能够改变控制权
function s.tgfilter(c)
	return c:IsControlerCanBeChanged()
end
-- 效果处理函数：特殊召唤对象怪兽后，根据自己场上「鹰身女郎」与「亚马逊」怪兽的数量选择并适用对应的后续效果
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时指定的对象怪兽
	local tc=Duel.GetFirstTarget()
	-- 确认对象怪兽仍与连锁相关且不受「王家长眠之谷」阻挡后，将其以表侧表示特殊召唤到自己场上
	if tc:IsRelateToChain() and aux.NecroValleyFilter()(tc) and Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)~=0 then
		-- 统计自己场上表侧表示的「鹰身女郎」以及「亚马逊」怪兽的总数量
		local ct=Duel.GetMatchingGroupCount(s.cfilter,tp,LOCATION_ONFIELD,0,nil)
		-- 检查是否满足“1只以上”分支：场上数量不少于1、魔法与陷阱区有空位且卡组存在「诱惑之镜壁」
		local b1=ct>=1 and Duel.GetLocationCount(tp,LOCATION_SZONE)>0 and Duel.IsExistingMatchingCard(s.setfilter,tp,LOCATION_DECK,0,1,nil)
		-- 检查是否满足“2只以上”分支：场上数量不少于2且对方场上有可改变控制权的怪兽
		local b2=ct>=2 and Duel.IsExistingMatchingCard(s.tgfilter,tp,0,LOCATION_MZONE,1,nil)
		-- 检查是否满足“3只以上”分支：场上数量不少于3且对方场上有怪兽
		local b3=ct>=3 and Duel.IsExistingMatchingCard(aux.TRUE,tp,0,LOCATION_MZONE,1,nil)
		if b1 or b2 or b3 then
			-- 让控制者从已满足条件的后续效果分支或“不适用效果”中选择1项
			local op=aux.SelectFromOptions(tp,
				{b1,aux.Stringid(id,1),1},  --"放置效果"
				{b2,aux.Stringid(id,2),2},  --"控制权获取"
				{b3,aux.Stringid(id,3),3},  --"怪兽破坏"
				{true,aux.Stringid(id,4),4})  --"不适用效果"
			if op==4 then return end
			-- 插入效果中断点，使之后的分支处理与前面的特殊召唤视为不同时处理
			Duel.BreakEffect()
			if op==1 then
				-- 发送选择提示：提示控制者选择要放置到场上的卡
				Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOFIELD)  --"请选择要放置到场上的卡"
				-- 从自己卡组选择1张「诱惑之镜壁」
				local sg=Duel.SelectMatchingCard(tp,s.setfilter,tp,LOCATION_DECK,0,1,1,nil)
				-- 将选中的「诱惑之镜壁」以表侧表示放置到自己的魔法与陷阱区域并使其效果适用
				Duel.MoveToField(sg:GetFirst(),tp,tp,LOCATION_SZONE,POS_FACEUP,true)
			elseif op==2 then
				-- 发送选择提示：提示控制者选择要获得控制权的对方怪兽
				Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CONTROL)  --"请选择要改变控制权的怪兽"
				-- 从对方场上选择1只可改变控制权的怪兽
				local sg=Duel.SelectMatchingCard(tp,s.tgfilter,tp,0,LOCATION_MZONE,1,1,nil)
				local tgc=sg:GetFirst()
				if tgc then
					-- 为选中的对方怪兽播放被选为目标的动画提示
					Duel.HintSelection(sg)
					-- 获得所选对方怪兽的控制权
					Duel.GetControl(tgc,tp)
				end
			elseif op==3 then
				-- 获取对方场上全部怪兽
				local sg=Duel.GetMatchingGroup(aux.TRUE,tp,0,LOCATION_MZONE,nil)
				-- 用效果将对方场上的怪兽全部破坏
				Duel.Destroy(sg,REASON_EFFECT)
			end
		end
	end
end
