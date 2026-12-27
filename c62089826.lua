--真の光
-- 效果：
-- 这个卡名的①的效果1回合只能使用1次。
-- ①：可以从以下效果选择1个发动。
-- ●从自己的手卡·墓地把1只「青眼白龙」特殊召唤。
-- ●同名卡不在自己的场上·墓地存在的1张有「青眼白龙」的卡名记述的魔法·陷阱卡从卡组到自己场上盖放。
-- ②：对方不能把自己的怪兽区域的「青眼白龙」作为效果的对象。
-- ③：魔法与陷阱区域的表侧表示的这张卡被送去墓地的场合发动。自己场上的怪兽全部破坏。
function c62089826.initial_effect(c)
	-- 注册本卡效果文本中记述了「青眼白龙」（89631139）卡名
	aux.AddCodeList(c,89631139)
	-- 永续魔陷/场地卡通用的“允许发动”空效果，无此效果则无法发动
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e1)
	-- ①：可以从以下效果选择1个发动。●从自己的手卡·墓地把1只「青眼白龙」特殊召唤。●同名卡不在自己的场上·墓地存在的1张有「青眼白龙」的卡名记述的魔法·陷阱卡从卡组到自己场上盖放。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(62089826,0))  --"选择效果发动"
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_SSET)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetHintTiming(0,TIMING_END_PHASE)
	e2:SetCountLimit(1,62089826)
	e2:SetTarget(c62089826.target)
	e2:SetOperation(c62089826.operation)
	c:RegisterEffect(e2)
	-- ②：对方不能把自己的怪兽区域的「青眼白龙」作为效果的对象。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_FIELD)
	e3:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
	e3:SetCode(EFFECT_CANNOT_BE_EFFECT_TARGET)
	e3:SetRange(LOCATION_SZONE)
	e3:SetTargetRange(LOCATION_MZONE,0)
	-- 指定保护对象为自己怪兽区域的「青眼白龙」
	e3:SetTarget(aux.TargetBoolFunction(Card.IsCode,89631139))
	-- 仅免疫对方玩家的效果取对象（aux.tgoval）
	e3:SetValue(aux.tgoval)
	c:RegisterEffect(e3)
	-- ③：魔法与陷阱区域的表侧表示的这张卡被送去墓地的场合发动。自己场上的怪兽全部破坏。（脚本缺陷：e4的SetCategory误设为CATEGORY_TOGRAVE，漏标了CATEGORY_DESTROY）
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(62089826,3))
	e4:SetCategory(CATEGORY_TOGRAVE)
	e4:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e4:SetCode(EVENT_TO_GRAVE)
	e4:SetCondition(c62089826.descon)
	e4:SetTarget(c62089826.destg)
	e4:SetOperation(c62089826.desop)
	c:RegisterEffect(e4)
end
-- 同名卡检查过滤：同卡名且在场上表侧表示或不在场上（即墓地）
function c62089826.cfilter(c,code)
	return c:IsCode(code) and (c:IsFaceup() or not c:IsOnField())
end
-- 第1个分支过滤：可特殊召唤的「青眼白龙」
function c62089826.filter1(c,e,tp)
	return c:IsCode(89631139) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 第2个分支过滤：记述「青眼白龙」卡名、可盖放且自己场上·墓地不存在同名卡的魔法·陷阱卡
function c62089826.filter2(c,tp)
	-- 检查卡记述了「青眼白龙」卡名、类型为魔法或陷阱且可以盖放
	return aux.IsCodeListed(c,89631139) and c:IsType(TYPE_SPELL+TYPE_TRAP) and c:IsSSetable()
		-- 检查自己场上（表侧表示）及墓地中不存在与该卡同名的卡
		and not Duel.IsExistingMatchingCard(c62089826.cfilter,tp,LOCATION_ONFIELD+LOCATION_GRAVE,0,1,nil,c:GetCode())
end
-- ①效果的选择分支及操作信息设置：检查两个分支的可发动性，选择后动态设置SetCategory与OperationInfo
function c62089826.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 判断自己怪兽区域是否有空位
	local b1=Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 判断手卡或墓地是否存在可特殊召唤的「青眼白龙」
		and Duel.IsExistingMatchingCard(c62089826.filter1,tp,LOCATION_HAND+LOCATION_GRAVE,0,1,nil,e,tp)
	-- 判断卡组是否存在满足条件的记述「青眼白龙」的魔法·陷阱卡
	local b2=Duel.IsExistingMatchingCard(c62089826.filter2,tp,LOCATION_DECK,0,1,nil,tp)
	if chk==0 then return b1 or b2 end
	local op=0
	if b1 and b2 then
		-- 两个分支都可执行时，让玩家在特殊召唤与盖放魔陷之间选择
		op=Duel.SelectOption(tp,aux.Stringid(62089826,1),aux.Stringid(62089826,2))  --"特殊召唤/放置魔陷"
	elseif b1 then
		-- 仅第1个分支可执行时，选择特殊召唤「青眼白龙」
		op=Duel.SelectOption(tp,aux.Stringid(62089826,1))  --"特殊召唤"
	else
		-- 仅第2个分支可执行时，选择从卡组盖放魔法·陷阱卡
		op=Duel.SelectOption(tp,aux.Stringid(62089826,2))+1  --"放置魔陷"
	end
	if op==0 then
		e:SetCategory(CATEGORY_SPECIAL_SUMMON)
		-- 声明本次效果将从手卡·墓地特殊召唤1只怪兽
		Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND+LOCATION_GRAVE)
	else
		e:SetCategory(CATEGORY_SSET)
	end
	e:SetLabel(op)
end
-- ①效果的处理：按所选分支从手卡·墓地特召「青眼白龙」或从卡组盖放记述「青眼白龙」的魔陷
function c62089826.operation(e,tp,eg,ep,ev,re,r,rp)
	if e:GetLabel()==0 then
		-- 若自己怪兽区域已无空位则中止特殊召唤处理
		if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
		-- 提示玩家选择要特殊召唤的怪兽
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		-- 从手卡或墓地选择1只符合条件的「青眼白龙」（经王家长眠之谷过滤）
		local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(c62089826.filter1),tp,LOCATION_HAND+LOCATION_GRAVE,0,1,1,nil,e,tp)
		if g:GetCount()>0 then
			-- 以表侧表示特殊召唤选中的「青眼白龙」
			Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
		end
	else
		-- 提示玩家选择要盖放的魔法·陷阱卡
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SET)  --"请选择要盖放的卡"
		-- 从卡组选择1张满足条件的记述「青眼白龙」的魔法·陷阱卡
		local g=Duel.SelectMatchingCard(tp,c62089826.filter2,tp,LOCATION_DECK,0,1,1,nil,tp)
		if g:GetCount()>0 then
			-- 将选中的魔法·陷阱卡盖放到自己场上
			Duel.SSet(tp,g:GetFirst())
		end
	end
end
-- ③效果的发动条件：此卡此前位于魔法与陷阱区域（不含场地区域）且为表侧表示
function c62089826.descon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsPreviousLocation(LOCATION_SZONE) and c:IsPreviousPosition(POS_FACEUP) and c:GetPreviousSequence()<5
end
-- ③效果的发动前处理：声明破坏自己怪兽区域的全部怪兽
function c62089826.destg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 获取自己怪兽区域的所有怪兽
	local g=Duel.GetFieldGroup(tp,LOCATION_MZONE,0)
	-- 声明本次效果将破坏自己场上的全部怪兽
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,#g,0,0)
end
-- ③效果的处理：将自己场上的全部怪兽以效果破坏
function c62089826.desop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取自己怪兽区域的所有怪兽
	local g=Duel.GetFieldGroup(tp,LOCATION_MZONE,0)
	if #g>0 then
		-- 以效果破坏自己场上的全部怪兽（真实缺陷YGO402：e4的SetCategory误写为CATEGORY_TOGRAVE且漏标了CATEGORY_DESTROY；e4本身无送墓操作而是全部破坏，应改为CATEGORY_DESTROY）
		Duel.Destroy(g,REASON_EFFECT)
	end
end
