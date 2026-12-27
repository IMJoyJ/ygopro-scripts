--サイバース・マジシャン
-- 效果：
-- 「电脑网仪式」降临。
-- ①：只要这张卡在怪兽区域存在，自己受到的全部伤害变成一半。
-- ②：只要自己场上有连接怪兽存在，对方不能选择自己场上的其他怪兽作为攻击对象，也不能作为效果的对象。
-- ③：只在这张卡和连接怪兽进行战斗的伤害计算时让这张卡的攻击力上升1000。
-- ④：这张卡被对方的效果破坏的场合才能发动。从卡组把1只电子界族怪兽加入手卡。
function c24731391.initial_effect(c)
	-- 记录该卡效果文本中记载了「电脑网仪式」（卡号34767865）的卡名
	aux.AddCodeList(c,34767865)
	c:EnableReviveLimit()
	-- 「电脑网仪式」降临。①：只要这张卡在怪兽区域存在，自己受到的全部伤害变成一半。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_CHANGE_DAMAGE)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetRange(LOCATION_MZONE)
	e1:SetTargetRange(1,0)
	e1:SetValue(c24731391.val)
	c:RegisterEffect(e1)
	-- ②：只要自己场上有连接怪兽存在，对方不能选择自己场上的其他怪兽作为攻击对象，
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetRange(LOCATION_MZONE)
	e2:SetTargetRange(0,LOCATION_MZONE)
	e2:SetCode(EFFECT_CANNOT_SELECT_BATTLE_TARGET)
	e2:SetCondition(c24731391.atcon)
	e2:SetValue(c24731391.atlimit)
	c:RegisterEffect(e2)
	-- 也不能作为效果的对象。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_FIELD)
	e3:SetCode(EFFECT_CANNOT_BE_EFFECT_TARGET)
	e3:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE+EFFECT_FLAG_SET_AVAILABLE)
	e3:SetRange(LOCATION_MZONE)
	e3:SetTargetRange(LOCATION_MZONE,0)
	e3:SetCondition(c24731391.atcon)
	e3:SetTarget(c24731391.tglimit)
	-- 设置该保护效果仅对对方的卡的效果生效（aux.tgoval 在效果发动玩家为自己控制者时返回true）
	e3:SetValue(aux.tgoval)
	c:RegisterEffect(e3)
	-- ③：只在这张卡和连接怪兽进行战斗的伤害计算时让这张卡的攻击力上升1000。
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_SINGLE)
	e4:SetCode(EFFECT_UPDATE_ATTACK)
	e4:SetCondition(c24731391.atkcon)
	e4:SetValue(1000)
	c:RegisterEffect(e4)
	-- ④：这张卡被对方的效果破坏的场合才能发动。从卡组把1只电子界族怪兽加入手卡。【缺陷提示：第45行 e5:SetCategory(CATEGORY_TOHAND) 漏写了 CATEGORY_SEARCH，尽管 SetOperationInfo 声明了从卡组加入手卡】
	local e5=Effect.CreateEffect(c)
	e5:SetDescription(aux.Stringid(24731391,0))
	e5:SetCategory(CATEGORY_TOHAND)
	e5:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e5:SetProperty(EFFECT_FLAG_DELAY)
	e5:SetCode(EVENT_DESTROYED)
	e5:SetCondition(c24731391.thcon)
	e5:SetTarget(c24731391.thtg)
	e5:SetOperation(c24731391.thop)
	c:RegisterEffect(e5)
end
-- 伤害数值修改回调：将即将受到的伤害值减半并向下取整
function c24731391.val(e,re,dam,r,rp,rc)
	return math.floor(dam/2)
end
-- 过滤条件：判断卡片是否为连接怪兽
function c24731391.filter(c)
	return c:IsType(TYPE_LINK)
end
-- 生效条件：判断自己怪兽区域是否存在至少1只连接怪兽
function c24731391.atcon(e)
	-- 检查自己怪兽区域是否存在至少1只连接怪兽
	return Duel.IsExistingMatchingCard(c24731391.filter,e:GetHandlerPlayer(),LOCATION_MZONE,0,1,nil)
end
-- 攻击对象限制回调：除这张卡自身外的其他怪兽不能被选为攻击对象
function c24731391.atlimit(e,c)
	return c~=e:GetHandler()
end
-- 效果对象限制回调：除这张卡自身外的其他怪兽不能成为对方效果的对象
function c24731391.tglimit(e,c)
	return c~=e:GetHandler()
end
-- 生效条件：判断是否处于伤害计算时，且与这张卡进行战斗的怪兽是连接怪兽
function c24731391.atkcon(e)
	local c=e:GetHandler()
	local bc=c:GetBattleTarget()
	-- 检查当前阶段为伤害计算时、存在战斗对象怪兽且其为连接怪兽
	return Duel.GetCurrentPhase()==PHASE_DAMAGE_CAL and bc and bc:IsType(TYPE_LINK)
end
-- 检索过滤条件：判断卡片是否为可以加入手卡的电子界族怪兽
function c24731391.thfilter(c)
	return c:IsRace(RACE_CYBERSE) and c:IsType(TYPE_MONSTER) and c:IsAbleToHand()
end
-- 发动条件：这张卡因对方玩家的效果而被破坏（且破坏前在自己场上/控制者为自己）
function c24731391.thcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsReason(REASON_EFFECT) and rp==1-tp and c:IsPreviousControler(tp)
end
-- 发动时的目标检测与操作信息设置：确认卡组存在可检索的电子界族怪兽并声明检索操作信息
function c24731391.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动条件检测：检查自己卡组是否存在至少1只可加入手卡的电子界族怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(c24731391.thfilter,tp,LOCATION_DECK,0,1,nil) end
	-- 设置当前连锁的操作信息为从自己卡组将1张卡加入手卡。【静态诊断 YGO316 核实为真实漏写缺陷：第45行 e5:SetCategory 仅写了 CATEGORY_TOHAND，未包含 CATEGORY_SEARCH，应在 SetCategory 中补上 +CATEGORY_SEARCH 以正确标识卡组检索效果】
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
-- 效果处理：让玩家从卡组选择1只电子界族怪兽加入手卡并给对方确认
function c24731391.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 向自己发送选择要加入手卡的卡片的提示消息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 让玩家从自己卡组选择1只满足条件的电子界族怪兽
	local g=Duel.SelectMatchingCard(tp,c24731391.thfilter,tp,LOCATION_DECK,0,1,1,nil)
	if g:GetCount()>0 then
		-- 将选中的怪兽以效果原因加入手卡
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		-- 将加入手卡的怪兽展示给对方确认
		Duel.ConfirmCards(1-tp,g)
	end
end
