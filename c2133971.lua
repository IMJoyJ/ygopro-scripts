--ユニオン・コントローラー
-- 效果：
-- 机械族·光属性怪兽＋「Y-机敏龙头」或「Z-无穷履带」
-- 把自己场上的上记的卡除外的场合才能从额外卡组特殊召唤。这个卡名的①的效果1回合只能使用1次。
-- ①：这张卡从额外卡组特殊召唤的场合才能发动。效果文本有「同盟怪兽」记述的1张魔法·陷阱卡从卡组加入手卡。
-- ②：1回合1次，自己主要阶段才能发动。机械族·光属性的1只通常怪兽或同盟怪兽从手卡特殊召唤。
local s,id,o=GetID()
-- 初始化卡片效果：声明融合素材卡名、注册融合与接触融合手续、开启苏生限制并注册特殊召唤限制及①②效果
function s.initial_effect(c)
	-- 声明融合素材中列出的特定卡名：「Y-机敏龙头」（6355563）与「Z-无穷履带」（33744268）
	aux.AddMaterialCodeList(c,6355563,33744268)
	-- 注册融合召唤手续：由满足matfilter1与matfilter2的各1只怪兽作为融合素材（允许融合替代）
	aux.AddFusionProcFun2(c,s.matfilter1,s.matfilter2,true)
	-- 注册接触融合手续：将自己场上满足matfilter3的素材卡表侧除外作为cost进行特殊召唤
	aux.AddContactFusionProcedure(c,s.matfilter3,LOCATION_ONFIELD,0,Duel.Remove,POS_FACEUP,REASON_COST)
	c:EnableReviveLimit()
	-- 把自己场上的上记的卡除外的场合才能从额外卡组特殊召唤。
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_SINGLE)
	e0:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e0:SetCode(EFFECT_SPSUMMON_CONDITION)
	e0:SetValue(s.splimit)
	c:RegisterEffect(e0)
	-- 这个卡名的①的效果1回合只能使用1次。①：这张卡从额外卡组特殊召唤的场合才能发动。效果文本有「同盟怪兽」记述的1张魔法·陷阱卡从卡组加入手卡。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"加入手卡"
	e1:SetCategory(CATEGORY_SEARCH+CATEGORY_TOHAND)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.thcon)
	e1:SetTarget(s.thtg)
	e1:SetOperation(s.thop)
	c:RegisterEffect(e1)
	-- ②：1回合1次，自己主要阶段才能发动。机械族·光属性的1只通常怪兽或同盟怪兽从手卡特殊召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"特殊召唤"
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1)
	e2:SetTarget(s.sptg)
	e2:SetOperation(s.spop)
	c:RegisterEffect(e2)
end
s.has_text_type=TYPE_UNION
-- 定义特殊召唤条件splimit：禁止从额外卡组以正规融合以外的效果特殊召唤（即在额外卡组时只能通过接触融合手续出场）
function s.splimit(e,se,sp,st)
	return not e:GetHandler():IsLocation(LOCATION_EXTRA)
end
-- 定义融合素材过滤函数matfilter1：判断素材是否为光属性·机械族怪兽（缺陷提示[YGO318]：内部IsAttribute应改用IsFusionAttribute）
function s.matfilter1(c)
	-- 检查卡片是否为光属性且机械族（脚本缺陷[YGO318]：融合召唤手续素材过滤使用了通用谓词IsAttribute，在ocgcore中未调用get_fusion_attribute，无法正确处理追加融合素材属性EFFECT_ADD_FUSION_ATTRIBUTE等效果，应改用IsFusionAttribute(ATTRIBUTE_LIGHT)；虽然本卡splimit限制不能从额外卡组通常融合召唤，但AddFusionProcFun2仍使用此过滤函数）
	return c:IsAttribute(ATTRIBUTE_LIGHT) and c:IsRace(RACE_MACHINE)
end
-- 定义融合素材过滤函数matfilter2：判断素材融合卡名是否为「Y-机敏龙头」或「Z-无穷履带」
function s.matfilter2(c)
	return c:IsFusionCode(6355563,33744268)
end
-- 定义接触融合素材过滤函数matfilter3：判断卡片能否作为cost除外，且为上述两只指定融合卡名之一或位于自己怪兽区
function s.matfilter3(c)
	return c:IsAbleToRemoveAsCost() and (c:IsFusionCode(6355563,33744268) or c:IsLocation(LOCATION_MZONE))
end
-- 定义①效果的发动条件thcon：检查这张卡是否从额外卡组特殊召唤出场
function s.thcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonLocation(LOCATION_EXTRA)
end
-- 定义检索过滤函数filter：判断是否为文本记述了「同盟怪兽」且能加入手卡的魔法·陷阱卡
function s.filter(c)
	-- 检查卡片是否为魔法·陷阱卡、文本记述TYPE_UNION且可以加入手卡
	return c:IsType(TYPE_SPELL+TYPE_TRAP) and aux.IsTypeInText(c,TYPE_UNION) and c:IsAbleToHand()
end
-- 定义①效果的target函数thtg：检查卡组是否存在可检索目标，向对方提示发动的效果并登记加入手卡的操作信息
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动可行性校验：确认自己卡组存在至少1张满足filter的卡
	if chk==0 then return Duel.IsExistingMatchingCard(s.filter,tp,LOCATION_DECK,0,1,nil) end
	-- 向对方发送提示：“对方选择了：加入手卡”
	Duel.Hint(HINT_OPSELECTED,1-tp,e:GetDescription())
	-- 设置操作信息：预计将自己卡组的1张卡加入手卡
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
-- 定义①效果的处理函数thop：从自己卡组选择1张满足filter的魔法·陷阱卡加入手卡并向对方确认
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 向己方发送选择提示：“请选择要加入手牌的卡”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 让己方从自己卡组选择1张满足filter条件的魔法·陷阱卡
	local g=Duel.SelectMatchingCard(tp,s.filter,tp,LOCATION_DECK,0,1,1,nil)
	if #g>0 then
		-- 将选出的卡加入持有者的手卡
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		-- 给对方确认加入手卡的卡片g
		Duel.ConfirmCards(1-tp,g)
	end
end
-- 定义②效果的特招过滤函数spfilter：判断是否为光属性·机械族且属于通常怪兽或同盟怪兽并能被当前效果特殊召唤的卡
function s.spfilter(c,e,tp)
	return c:IsAttribute(ATTRIBUTE_LIGHT) and c:IsRace(RACE_MACHINE) and c:IsType(TYPE_NORMAL+TYPE_UNION) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 定义②效果的target函数sptg：检查自己怪兽区是否有空位且手卡是否存在满足spfilter的怪兽
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动可行性校验：确认自己主要怪兽区至少有1个空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查自己手卡是否存在至少1只满足spfilter且能被特殊召唤的怪兽
		and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_HAND,0,1,nil,e,tp) end
	-- 向对方发送提示：“对方选择了：特殊召唤”
	Duel.Hint(HINT_OPSELECTED,1-tp,e:GetDescription())
	-- 设置操作信息：预计从己方手卡特殊召唤1只怪兽
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND)
end
-- 定义②效果的处理函数spop：确认怪兽区空位后，从自己手卡选择1只光属性·机械族的通常怪兽或同盟怪兽表侧特殊召唤
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 处理时再次确认自己怪兽区是否有空位，无空位则中止
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 向己方发送选择提示：“请选择要特殊召唤的卡”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让己方从自己手卡选择1只满足spfilter的怪兽
	local g=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_HAND,0,1,1,nil,e,tp)
	if g:GetCount()>0 then
		-- 将选出的怪兽以表侧表示特殊召唤到己方场上
		Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
	end
end
