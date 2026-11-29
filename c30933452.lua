--海晶乙女ブルークリスタルハート
local s,id,o=GetID()
-- 初始化卡片效果：设置连接召唤条件、起动苏生效果(e1)、作为连接素材送墓的堆墓效果(e2)及全局连接素材检查(ge1)
function s.initial_effect(c)
	-- 设置连接召唤条件：需要2只「海晶少女」怪兽作为连接素材
	aux.AddLinkProcedure(c,aux.FilterBoolFunction(Card.IsLinkSetCard,0x12b),2,2)
	c:EnableReviveLimit()
	-- 这个卡名的①②的效果1回合各能使用1次。①：以自己墓地1只「海晶少女」连接怪兽为对象才能发动。那只怪兽在作为这张卡所连接区的自己场上特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.sptg)
	e1:SetOperation(s.spop)
	c:RegisterEffect(e1)
	-- ②：这张卡作为连接3以上的「海晶少女」连接怪兽的连接素材送去墓地的场合才能发动。从卡组把1张「海晶少女」卡送去墓地。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_TOGRAVE)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_BE_MATERIAL)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCountLimit(1,id+o)
	e2:SetCondition(s.tgcon)
	e2:SetTarget(s.tgtg)
	e2:SetOperation(s.tgop)
	c:RegisterEffect(e2)
	if not s.global_check then
		s.global_check=true
		-- （全局辅助效果：记录以「海晶少女 水晶心」为素材连接召唤的连接怪兽标记，以供相关卡片判定。）
		local ge1=Effect.CreateEffect(c)
		ge1:SetType(EFFECT_TYPE_FIELD)
		ge1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_SET_AVAILABLE+EFFECT_FLAG_IGNORE_RANGE)
		ge1:SetCode(EFFECT_MATERIAL_CHECK)
		ge1:SetValue(s.valcheck)
		-- 注册全局范围的素材检查持续效果
		Duel.RegisterEffect(ge1,0)
	end
end
-- 素材检查回调：若连接召唤的怪兽使用了「海晶少女 水晶心」作为连接素材，则为其添加客户端提示标记
function s.valcheck(e,c)
	local g=c:GetMaterial()
	if c:IsType(TYPE_LINK) and g:IsExists(Card.IsLinkCode,1,nil,67712104) then
		c:RegisterFlagEffect(91027843,RESET_EVENT+0x4fe0000,EFFECT_FLAG_CLIENT_HINT,1,0,aux.Stringid(91027843,0))  --"「海晶少女 水晶心」为素材作连接召唤"
	end
end
-- 过滤函数：筛选可特殊召唤至这张卡所连接区的「海晶少女」连接怪兽
function s.spfilter(c,e,tp,zone)
	return c:IsSetCard(0x12b) and c:IsType(TYPE_LINK) and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP,tp,zone)
end
-- ①效果的发动检查与取对象处理：获取这张卡所连接区并确认墓地存在可特召对象
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	local zone=bit.band(e:GetHandler():GetLinkedZone(tp),0x1f)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and s.spfilter(chkc,e,tp,zone) end
	-- 检查自己怪兽区是否有至少1个空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查自己墓地是否存在可在所连接区特殊召唤的「海晶少女」连接怪兽
		and Duel.IsExistingTarget(s.spfilter,tp,LOCATION_GRAVE,0,1,nil,e,tp,zone) end
	-- 向玩家发送选择特殊召唤对象怪兽的提示信息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 从自己墓地选择1只符合条件的「海晶少女」连接怪兽作为效果对象
	local g=Duel.SelectTarget(tp,s.spfilter,tp,LOCATION_GRAVE,0,1,1,nil,e,tp,zone)
	-- 设置当前连锁包含将对象怪兽特殊召唤的操作信息
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
end
-- ①效果的处理：确认自身与对象怪兽仍在连锁中且不受王家长眠之谷影响后，将其特殊召唤至所连接区
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取当前连锁选定的目标怪兽
	local tc=Duel.GetFirstTarget()
	local zone=bit.band(e:GetHandler():GetLinkedZone(tp),0x1f)
	-- 检查自身与对象均与连锁保持联系、对象不受王家长眠之谷影响且连接区可用
	if c:IsRelateToChain() and tc:IsRelateToChain() and aux.NecroValleyFilter()(tc) and zone~=0 then
		-- 将对象怪兽表侧表示特殊召唤到这张卡所连接区的自己场上
		Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP,zone)
	end
end
-- ②效果的发动条件：检查这张卡是否在墓地且作为连接3以上的「海晶少女」怪兽的连接素材
function s.tgcon(e,tp,eg,ep,ev,re,r,rp)
	local rc=e:GetHandler():GetReasonCard()
	return rc and e:GetHandler():IsLocation(LOCATION_GRAVE) and r==REASON_LINK and rc:IsSetCard(0x12b) and rc:IsLinkAbove(3)
end
-- 过滤函数：筛选可以送去墓地的「海晶少女」卡
function s.tgfilter(c)
	return c:IsSetCard(0x12b) and c:IsAbleToGrave()
end
-- ②效果的发动检查与信息设置：确认卡组中有「海晶少女」卡并设置送墓操作信息
function s.tgtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查卡组中是否存在至少1张可送去墓地的「海晶少女」卡
	if chk==0 then return Duel.IsExistingMatchingCard(s.tgfilter,tp,LOCATION_DECK,0,1,nil) end
	-- 设置当前连锁包含从卡组把1张卡送去墓地的操作信息
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,nil,1,tp,LOCATION_DECK)
end
-- ②效果的处理：从卡组选择1张「海晶少女」卡送去墓地
function s.tgop(e,tp,eg,ep,ev,re,r,rp)
	-- 向玩家发送选择要送去墓地的卡的提示信息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 从自己卡组选择1张可送去墓地的「海晶少女」卡
	local g=Duel.SelectMatchingCard(tp,s.tgfilter,tp,LOCATION_DECK,0,1,1,nil)
	if g:GetCount()>0 then
		-- 将所选卡片以效果送去墓地
		Duel.SendtoGrave(g,REASON_EFFECT)
	end
end
