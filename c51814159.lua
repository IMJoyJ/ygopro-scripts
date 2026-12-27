--RR－ネクロ・ヴァルチャー
-- 效果：
-- ①：1回合1次，把自己场上1只「急袭猛禽」怪兽解放，以自己墓地1张「升阶魔法」魔法卡为对象才能发动。那张卡加入手卡。这个效果的发动后，直到回合结束时自己不用「升阶魔法」魔法卡的效果不能把怪兽超量召唤。
function c51814159.initial_effect(c)
	-- ①：1回合1次，把自己场上1只「急袭猛禽」怪兽解放，以自己墓地1张「升阶魔法」魔法卡为对象才能发动。那张卡加入手卡。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(51814159,0))
	e1:SetCategory(CATEGORY_TOHAND)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1)
	e1:SetCost(c51814159.thcost)
	e1:SetTarget(c51814159.thtg)
	e1:SetOperation(c51814159.thop)
	c:RegisterEffect(e1)
end
-- 效果的发动代价函数：检查并让玩家解放自己场上1只「急袭猛禽」（0xba）怪兽作为发动代价
function c51814159.thcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动代价合法性检查（chk==0）：确认自己场上存在至少1只可解放的「急袭猛禽」（0xba）怪兽
	if chk==0 then return Duel.CheckReleaseGroup(tp,Card.IsSetCard,1,nil,0xba) end
	-- 让玩家从自己场上选择1只可解放的「急袭猛禽」（0xba）怪兽 g
	local g=Duel.SelectReleaseGroup(tp,Card.IsSetCard,1,1,nil,0xba)
	-- 以代价原因（REASON_COST）解放所选的「急袭猛禽」怪兽 g
	Duel.Release(g,REASON_COST)
end
-- 过滤可回收的卡片：须属于「升阶魔法」（0x95）字段、为魔法卡（TYPE_SPELL）且可以加入手卡
function c51814159.thfilter(c)
	return c:IsSetCard(0x95) and c:IsType(TYPE_SPELL) and c:IsAbleToHand()
end
-- 效果的发动检查与目标选择函数：确认自己墓地存在符合条件的「升阶魔法」魔法卡，让玩家选择1张作为对象并设置操作信息
function c51814159.thtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and c51814159.thfilter(chkc) end
	-- 发动合法性检查（chk==0）：确认自己墓地存在至少1张可成为对象的「升阶魔法」魔法卡
	if chk==0 then return Duel.IsExistingTarget(c51814159.thfilter,tp,LOCATION_GRAVE,0,1,nil) end
	-- 向发动玩家发送提示信息“请选择要加入手牌的卡”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 让玩家从自己墓地选择1张满足 thfilter 条件的「升阶魔法」魔法卡作为本效果对象
	local g=Duel.SelectTarget(tp,c51814159.thfilter,tp,LOCATION_GRAVE,0,1,1,nil)
	-- 设置操作信息：声明本效果将使所选对象加入手卡（CATEGORY_TOHAND）
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,g,1,0,0)
end
-- 效果处理函数：若目标卡仍与效果有联系则将其加入手卡，并为自己注册直到回合结束时的超量召唤限制效果
function c51814159.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时选定的墓地「升阶魔法」魔法卡对象 tc
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- 将仍与本效果有联系的目标卡 tc 加入持有者手卡
		Duel.SendtoHand(tc,nil,REASON_EFFECT)
	end
	-- 这个效果的发动后，直到回合结束时自己不用「升阶魔法」魔法卡的效果不能把怪兽超量召唤。【真实缺陷/YGO389】限制回调 splimit 中直接调用 se:GetHandler() 未对 se 判空，当 se 为 nil（如正规超量召唤或非连锁校验路径）时会触发运行时 Lua 报错。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetTargetRange(1,0)
	e1:SetTarget(c51814159.splimit)
	e1:SetReset(RESET_PHASE+PHASE_END)
	-- 为发动玩家注册持续至回合结束时的特殊召唤限制效果 e1（EFFECT_CANNOT_SPECIAL_SUMMON）
	Duel.RegisterEffect(e1,tp)
end
-- 特殊召唤限制回调：判定当召唤方式包含超量召唤时，若非「升阶魔法」（0x95）卡片的效果则禁止；另缺少对「升阶魔法」魔法卡（TYPE_SPELL）的类型检查且缺少对 se 的判空保护
function c51814159.splimit(e,c,sump,sumtype,sumpos,targetp,se)
	-- 【真实缺陷/YGO389】直接解引用回调第7参数 se（se:GetHandler()）而缺少判空保护。在正规超量召唤或非连锁 IsPlayerCanSpecialSummon* 校验路径中 se 可能为 nil，会直接抛出 attempt to index local 'se' (a nil value) 运行时错误。正确写法应判空且将 se==nil 视为不允许超量召唤：return bit.band(sumtype,SUMMON_TYPE_XYZ)==SUMMON_TYPE_XYZ and (not se or not se:GetHandler():IsSetCard(0x95))（如严格按卡文还应同时校验魔法卡类型）。
	return bit.band(sumtype,SUMMON_TYPE_XYZ)==SUMMON_TYPE_XYZ and not se:GetHandler():IsSetCard(0x95)
end
