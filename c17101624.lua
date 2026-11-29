--ハーピィ・レディ－魅惑の舞い－
local s,id,o=GetID()
-- 注册卡名变更效果以及这张卡的①②效果（包含召唤和特殊召唤触发的检索效果）
function s.initial_effect(c)
	-- 注册在怪兽区·墓地存在时卡名当作「鹰身女郎」使用的效果
	aux.EnableChangeCode(c,76812113,LOCATION_MZONE+LOCATION_GRAVE)
	-- 这个卡名的①②的效果1回合各能使用1次。①：自己·对方的主要阶段，以自己场上1只表侧表示的风·地属性怪兽为对象才能发动。那只怪兽回到手卡·额外卡组，这张卡从手卡特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,1))
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SPECIAL_SUMMON+CATEGORY_TOEXTRA)
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetRange(LOCATION_HAND)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCountLimit(1,id)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_MAIN_END)
	e1:SetCondition(s.spcon)
	e1:SetTarget(s.sptg)
	e1:SetOperation(s.spop)
	c:RegisterEffect(e1)
	-- ②：这张卡召唤·特殊召唤的场合才能发动。从卡组把1张有「鹰身女郎」的卡名记述的魔法·陷阱卡加入手卡。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,2))
	e2:SetCategory(CATEGORY_SEARCH+CATEGORY_TOHAND)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_SUMMON_SUCCESS)
	e2:SetCountLimit(1,id+o)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetTarget(s.thtg)
	e2:SetOperation(s.thop)
	c:RegisterEffect(e2)
	local e3=e2:Clone()
	e3:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e3)
end
-- ①效果的发动条件函数：判断当前是否处于主要阶段
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	-- 返回当前是否处于自己或对方的主要阶段
	return Duel.IsMainPhase()
end
-- 过滤自己场上表侧表示的风或地属性、可回手卡或额外卡组且离场后有怪兽区空位可特殊召唤本卡的怪兽
function s.spfilter(c,tp)
	return c:IsAttribute(ATTRIBUTE_WIND+ATTRIBUTE_EARTH) and c:IsFaceup() and (c:IsAbleToHand() or c:IsAbleToExtra())
		-- 检查该怪兽离场后自己场上是否有可用的怪兽区空位
		and Duel.GetMZoneCount(tp,c)>0
end
-- ①效果的Target函数：验证对象合法性，并检查本卡能否特殊召唤以及场上是否存在可作为对象的怪兽
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_MZONE) and s.spfilter(chkc,tp) end
	local c=e:GetHandler()
	if chk==0 then return c:IsCanBeSpecialSummoned(e,0,tp,false,false)
		-- 检查自己怪兽区是否存在至少1只满足条件的取对象怪兽
		and Duel.IsExistingTarget(s.spfilter,tp,LOCATION_MZONE,0,1,nil,tp) end
	-- 向控制者发送“请选择要返回手牌的卡”的提示信息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RTOHAND)  --"请选择要返回手牌的卡"
	-- 让玩家从自己怪兽区选择1只满足条件的怪兽作为效果对象
	local g=Duel.SelectTarget(tp,s.spfilter,tp,LOCATION_MZONE,0,1,1,nil,tp)
	-- 登记将所选对象卡返回手卡的操作信息
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,g,1,0,0)
	-- 登记特殊召唤本卡的操作信息
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
end
-- ①效果的Operation函数：将对象怪兽返回手卡或额外卡组，若成功离场则从手卡特殊召唤本卡
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取本次效果选定的对象怪兽
	local tc=Duel.GetFirstTarget()
	-- 确认对象怪兽仍与连锁相关且为怪兽后，以效果将其返回手卡（或额外卡组）
	if tc:IsRelateToChain() and tc:IsType(TYPE_MONSTER) and Duel.SendtoHand(tc,nil,REASON_EFFECT)>0
		and tc:IsLocation(LOCATION_HAND+LOCATION_EXTRA) and c:IsRelateToChain() then
		-- 将本卡以表侧表示特殊召唤到自己场上
		Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)
	end
end
-- 过滤记述有「鹰身女郎」卡名、可加入手卡的魔法·陷阱卡
function s.filter(c)
	-- 检查卡片效果文本是否记述「鹰身女郎」、是否为魔法·陷阱卡且能否加入手卡
	return aux.IsCodeListed(c,76812113) and c:IsType(TYPE_SPELL+TYPE_TRAP) and c:IsAbleToHand()
end
-- ②效果的Target函数：检查卡组是否存在可检索的卡并登记回手操作信息
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动条件检测：检查自己卡组中是否存在至少1张满足条件的魔法·陷阱卡
	if chk==0 then return Duel.IsExistingMatchingCard(s.filter,tp,LOCATION_DECK,0,1,nil) end
	-- 登记从自己卡组把1张卡加入手卡的操作信息
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
-- ②效果的Operation函数：从卡组选择1张满足条件的卡加入手卡并向对方展示
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 向控制者发送“请选择要加入手牌的卡”的提示信息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 让玩家从自己卡组选择1张满足条件的魔法·陷阱卡
	local g=Duel.SelectMatchingCard(tp,s.filter,tp,LOCATION_DECK,0,1,1,nil)
	if #g>0 then
		-- 以效果将选中的卡加入控制者手卡
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		-- 给对方玩家确认加入手卡的卡
		Duel.ConfirmCards(1-tp,g)
	end
end
