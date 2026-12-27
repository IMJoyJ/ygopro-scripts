--ボーン・デーモン
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：这张卡在手卡·墓地存在的场合，从自己的手卡·场上把这张卡以外的1张卡送去墓地才能发动。这张卡特殊召唤。这个效果的发动后，直到回合结束时自己不是龙族·暗属性同调怪兽不能从额外卡组特殊召唤。
-- ②：以自己场上1只表侧表示怪兽为对象才能发动。从手卡·卡组把1只恶魔族调整送去墓地，作为对象的怪兽的等级上升或下降1星。
local s,id,o=GetID()
-- 初始化卡片效果：注册手卡·墓地特召的①效果与场上调星堆墓的②效果
function s.initial_effect(c)
	-- ①：这张卡在手卡·墓地存在的场合，从自己的手卡·场上把这张卡以外的1张卡送去墓地才能发动。这张卡特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_HAND+LOCATION_GRAVE)
	e1:SetCountLimit(1,id)
	e1:SetCost(s.spcost)
	e1:SetTarget(s.sptg)
	e1:SetOperation(s.spop)
	c:RegisterEffect(e1)
	-- ②：以自己场上1只表侧表示怪兽为对象才能发动。从手卡·卡组把1只恶魔族调整送去墓地，作为对象的怪兽的等级上升或下降1星。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,3))
	e2:SetCategory(CATEGORY_TOGRAVE)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,id+o)
	e2:SetTarget(s.target)
	e2:SetOperation(s.operation)
	c:RegisterEffect(e2)
end
-- 定义①效果代价过滤函数：可作为代价送去墓地且送墓后自己场上仍有可用怪兽区空位
function s.costfilter(c,tp)
	-- 检查该卡能否作为代价送墓且它离场后自己怪兽区至少有1个空位
	return c:IsAbleToGraveAsCost() and Duel.GetMZoneCount(tp,c)>0
end
-- 定义①效果的代价函数：从手卡·场上把这张卡以外的1张卡送去墓地
function s.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	-- 发动检查：确认自己手卡·场上存在这张卡以外且满足条件的1张卡可送去墓地
	if chk==0 then return Duel.IsExistingMatchingCard(s.costfilter,tp,LOCATION_ONFIELD+LOCATION_HAND,0,1,c,tp) end
	-- 提示玩家选择要送去墓地的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 从自己手卡·场上选择1张除自身外的符合条件卡片
	local g=Duel.SelectMatchingCard(tp,s.costfilter,tp,LOCATION_ONFIELD+LOCATION_HAND,0,1,1,c,tp)
	-- 将选中的卡作为代价送去墓地
	Duel.SendtoGrave(g,REASON_COST)
end
-- 定义①效果的对象检查函数：检查自身能否特殊召唤并登记操作信息
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 登记特殊召唤自身的操作信息
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- 定义①效果的处理函数：特殊召唤自身并施加本回合额外卡组特殊召唤限制
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) then
		-- 将这张卡以表侧表示特殊召唤到自己场上
		Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)
	end
	-- 这个效果的发动后，直到回合结束时自己不是龙族·暗属性同调怪兽不能从额外卡组特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetReset(RESET_PHASE+PHASE_END)
	e1:SetTargetRange(1,0)
	e1:SetTarget(s.splimit)
	-- 为自己注册持续到本回合结束时的特殊召唤限制效果
	Duel.RegisterEffect(e1,tp)
end
-- 定义额外卡组特召限制条件：仅限制来自额外卡组且不是龙族·暗属性同调怪兽的怪兽
function s.splimit(e,c)
	return c:IsLocation(LOCATION_EXTRA)
		and not (c:IsRace(RACE_DRAGON) and c:IsAttribute(ATTRIBUTE_DARK) and c:IsType(TYPE_SYNCHRO))
end
-- 定义②效果的对象过滤函数：表侧表示且等级在1星以上的怪兽
function s.filter(c)
	return c:IsFaceup() and c:IsLevelAbove(1)
end
-- 定义②效果的堆墓过滤函数：恶魔族调整怪兽且可送去墓地
function s.tgfilter(c)
	return c:IsRace(RACE_FIEND) and c:IsType(TYPE_TUNER) and c:IsAbleToGrave()
end
-- 定义②效果的对象检查与选择函数（真实缺陷[YGO304]：第68行if chkc分支漏写chkc:IsControler(tp)）
function s.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 真实缺陷[YGO304]：对象转移校验分支缺少单侧控制者限定chkc:IsControler(tp)，与卡文「自己场上」及下方单侧IsExistingTarget/SelectTarget(tp,LOCATION_MZONE,0)矛盾；实战中若被改变对象的效果转移，可能错误允许以对方场上怪兽为对象，正确写法应为if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and s.filter(chkc) end
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and s.filter(chkc) end
	-- 发动检查：确认自己场上存在至少1只符合条件的表侧表示怪兽可作为对象
	if chk==0 then return Duel.IsExistingTarget(s.filter,tp,LOCATION_MZONE,0,1,nil)
		-- 且自己手卡·卡组存在至少1只符合条件的恶魔族调整怪兽可送去墓地
		and Duel.IsExistingMatchingCard(s.tgfilter,tp,LOCATION_HAND+LOCATION_DECK,0,1,nil) end
	-- 提示玩家选择要作为对象的表侧表示怪兽
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
	-- 从自己场上选择1只表侧表示且有等级的怪兽作为对象
	local g=Duel.SelectTarget(tp,s.filter,tp,LOCATION_MZONE,0,1,1,nil)
	-- 登记从手卡·卡组把1张卡送去墓地的操作信息
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,nil,1,tp,LOCATION_HAND+LOCATION_DECK)
end
-- 定义②效果的处理函数：从手卡·卡组堆墓1只恶魔族调整，并使对象怪兽等级上升或下降1星
function s.operation(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取自己手卡·卡组中所有可送墓的恶魔族调整怪兽
	local g=Duel.GetMatchingGroup(s.tgfilter,tp,LOCATION_HAND+LOCATION_DECK,0,nil)
	if #g==0 then return end
	-- 提示玩家选择要送去墓地的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	local tg=g:Select(tp,1,1,nil):GetFirst()
	-- 获取发动时指定为对象的场上怪兽
	local tc=Duel.GetFirstTarget()
	-- 将选中的恶魔族调整以效果原因送去墓地并确认其确实进入墓地
	if Duel.SendtoGrave(tg,REASON_EFFECT)>0 and tg:IsLocation(LOCATION_GRAVE)
		and tc:IsFaceup() and tc:IsRelateToEffect(e) then
		local sel=0
		local lvl=1
		if tc:IsLevel(1) then
			-- 若对象怪兽等级为1，则只提供「等级上升」选项（避免等级降到0）
			sel=Duel.SelectOption(tp,aux.Stringid(id,1))  --"等级上升"
		else
			-- 否则让玩家选择「等级上升」或「等级下降」
			sel=Duel.SelectOption(tp,aux.Stringid(id,1),aux.Stringid(id,2))  --"等级上升/等级下降"
		end
		if sel==1 then
			lvl=-1
		end
		-- 作为对象的怪兽的等级上升或下降1星。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_LEVEL)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetValue(lvl)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e1)
	end
end
