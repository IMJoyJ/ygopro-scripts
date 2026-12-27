--アルトメギア・ヴァンダリズム－襲撃－
-- 效果：
-- 这个卡名的卡在1回合只能发动1张，这个卡名的②的效果1回合只能使用1次。
-- ①：作为这张卡的发动时的效果处理，可以从卡组把1只「无垢者 米底乌斯」加入手卡。
-- ②：以自己场上1只表侧表示怪兽为对象才能发动。这个回合，把那只表侧表示怪兽作为融合素材的场合，可以当作「神艺」怪兽使用。
-- ③：自己场上的「神艺学都 神艺学园」被效果破坏的场合，可以作为代替把场上的这张卡送去墓地。
local s,id,o=GetID()
-- 初始化卡片效果：登记卡名记述，并注册①发动检索、②赋予融合素材「神艺」字段、③替「神艺学都 神艺学园」代破三个效果
function s.initial_effect(c)
	-- 记录这张卡的文本记述了「无垢者 米底乌斯」(97556336)和「神艺学都 神艺学园」(74733322)
	aux.AddCodeList(c,97556336,74733322)
	-- 这个卡名的卡在1回合只能发动1张。①：作为这张卡的发动时的效果处理，可以从卡组把1只「无垢者 米底乌斯」加入手卡。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id+EFFECT_COUNT_CODE_OATH)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
	-- 这个卡名的②的效果1回合只能使用1次。②：以自己场上1只表侧表示怪兽为对象才能发动。这个回合，把那只表侧表示怪兽作为融合素材的场合，可以当作「神艺」怪兽使用。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,0))  --"当作「神艺」怪兽"
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_SZONE)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetCountLimit(1,id)
	e2:SetTarget(s.fstg)
	e2:SetOperation(s.fsop)
	c:RegisterEffect(e2)
	-- ③：自己场上的「神艺学都 神艺学园」被效果破坏的场合，可以作为代替把场上的这张卡送去墓地。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_CONTINUOUS+EFFECT_TYPE_FIELD)
	e3:SetCode(EFFECT_DESTROY_REPLACE)
	e3:SetRange(LOCATION_SZONE)
	e3:SetCountLimit(1)
	e3:SetTarget(s.reptg)
	e3:SetValue(s.repval)
	e3:SetOperation(s.repop)
	c:RegisterEffect(e3)
end
-- 定义①效果的检索过滤条件：卡号为「无垢者 米底乌斯」(97556336)且可以加入手卡
function s.thfilter(c)
	return c:IsCode(97556336) and c:IsAbleToHand()
end
-- ①效果处理函数：卡组存在满足条件的「无垢者 米底乌斯」时，可选择将其加入手卡并展示
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 从自己卡组获取所有满足thfilter条件的「无垢者 米底乌斯」卡片组
	local g=Duel.GetMatchingGroup(s.thfilter,tp,LOCATION_DECK,0,nil)
	-- 若卡组存在可检索的卡，询问发动玩家是否将其加入手卡
	if g:GetCount()>0 and Duel.SelectYesNo(tp,aux.Stringid(id,1)) then  --"是否把怪兽加入手卡？"
		-- 向发动玩家提示“请选择要加入手牌的卡”
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
		local sg=g:Select(tp,1,1,nil)
		-- 将选出的1只「无垢者 米底乌斯」加入发动玩家手卡
		Duel.SendtoHand(sg,nil,REASON_EFFECT)
		-- 给对方确认加入手卡的卡
		Duel.ConfirmCards(1-tp,sg)
	end
end
-- 定义②效果的取对象过滤条件：表侧表示且尚不具有「神艺」(0x1cd)字段的怪兽
function s.filter(c)
	return c:IsFaceup() and not c:IsSetCard(0x1cd)
end
-- ②效果的target函数：检查并选择自己场上1只满足filter条件的表侧表示怪兽作为对象
function s.fstg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and chkc:IsFaceup() end
	-- 发动时检查自己怪兽区域是否存在至少1只满足filter条件的表侧表示怪兽
	if chk==0 then return Duel.IsExistingTarget(s.filter,tp,LOCATION_MZONE,0,1,nil) end
	-- 向发动玩家提示“请选择表侧表示的卡”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
	-- 取对象选择自己怪兽区域的1只满足filter条件的表侧表示怪兽
	Duel.SelectTarget(tp,s.filter,tp,LOCATION_MZONE,0,1,1,nil)
end
-- ②效果处理函数：若对象仍有效且表侧表示，则附加客户端提示并在本回合内赋予作为融合素材时视为「神艺」怪兽的效果
function s.fsop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时取对象的目标怪兽
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToChain() and tc:IsFaceup() and tc:IsType(TYPE_MONSTER) then
		tc:RegisterFlagEffect(0,RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END,EFFECT_FLAG_CLIENT_HINT,1,0,aux.Stringid(id,2))  --"「神艺学的破坏-袭击-」效果适用中"
		-- 这个回合，把那只表侧表示怪兽作为融合素材的场合，可以当作「神艺」怪兽(0x1cd)使用。
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_ADD_FUSION_SETCODE)
		-- 设置单卡永续效果e1的作用范围为怪兽区域（【真实脚本缺陷/YGO302】ocgcore/effect.cpp仅在同时设置EFFECT_FLAG_SINGLE_RANGE时才检查SetRange范围限制；此处e1为EFFECT_TYPE_SINGLE但未设置EFFECT_FLAG_SINGLE_RANGE，导致SetRange(LOCATION_MZONE)完全不生效成为死配置。虽有RESET_EVENT+RESETS_STANDARD在离场/变里侧时通常会自动重置，但规范上应补充e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)或移除无效的SetRange）
		e1:SetRange(LOCATION_MZONE)
		e1:SetValue(0x1cd)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e1)
	end
end
-- 定义③效果的代破过滤条件：自己场上表侧表示的「神艺学都 神艺学园」(74733322)因效果破坏（且非替代原因）
function s.repfilter(c,tp)
	return c:IsFaceup() and c:IsCode(74733322) and c:IsControler(tp)
		and c:IsReason(REASON_EFFECT) and not c:IsReason(REASON_REPLACE)
end
-- ③效果的替代破坏检查函数：chk==0时确认自身未被确定破坏且被破坏卡组eg中存在满足repfilter的卡
function s.reptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return not e:GetHandler():IsStatus(STATUS_DESTROY_CONFIRMED)
		and eg:IsExists(s.repfilter,1,nil,tp) end
	-- 弹出提示让玩家选择是否适用这张卡的破坏替代效果（96为替代破坏默认提示）
	return Duel.SelectEffectYesNo(tp,e:GetHandler(),96)
end
-- ③效果的替代破坏过滤回调函数：判断每张将破坏的卡是否符合repfilter并可由本效果替代
function s.repval(e,c)
	return s.repfilter(c,e:GetHandlerPlayer())
end
-- ③效果的替代破坏执行函数：将场上的这张卡送去墓地代替破坏
function s.repop(e,tp,eg,ep,ev,re,r,rp)
	-- 将场上的这张卡以效果送去墓地
	Duel.SendtoGrave(e:GetHandler(),REASON_EFFECT)
end
