--クリビー
-- 效果：
-- 这个卡名在规则上也当作「栗子球」卡使用。这个卡名的①的效果1回合只能使用1次。
-- ①：这张卡或者自己的「栗子球」怪兽被战斗破坏时才能发动。从卡组把有「栗子球」的卡名记述的1张魔法·陷阱卡加入手卡。
-- ②：1回合1次，自己场上有其他的「栗子球」怪兽存在的场合，对方怪兽的攻击宣言时才能发动。这张卡以外的自己场上的全部怪兽的攻击力直到回合结束时变成0，那次攻击无效。
function c71036835.initial_effect(c)
	-- 在卡上注册所记述的卡名「栗子球」（40640057），供「有『栗子球』卡名记述」等相关检索与判定使用
	aux.AddCodeList(c,40640057)
	-- ①：这张卡或者自己的「栗子球」怪兽被战斗破坏时才能发动。从卡组把有「栗子球」的卡名记述的1张魔法·陷阱卡加入手卡。（此处为这张卡自身被战斗破坏时的单体诱发效果，与克隆后的e2共用1回合1次的同名卡限制）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(71036835,0))
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_BATTLE_DESTROYED)
	e1:SetCountLimit(1,71036835)
	e1:SetTarget(c71036835.thtg)
	e1:SetOperation(c71036835.thop)
	c:RegisterEffect(e1)
	local e2=e1:Clone()
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCondition(c71036835.thcon)
	c:RegisterEffect(e2)
	-- ②：1回合1次，自己场上有其他的「栗子球」怪兽存在的场合，对方怪兽的攻击宣言时才能发动。这张卡以外的自己场上的全部怪兽的攻击力直到回合结束时变成0，那次攻击无效。（注：脚本存在多处缺陷——e3设为二速EFFECT_TYPE_QUICK_O而官方裁定为诱发效果；atfilter被negcon与negop复用导致发动条件误限攻击力>=1、处理时误限仅「栗子球」怪兽且漏排除非同一张卡）
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(71036835,1))
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCode(EVENT_ATTACK_ANNOUNCE)
	e3:SetCountLimit(1)
	e3:SetCondition(c71036835.negcon)
	e3:SetOperation(c71036835.negop)
	c:RegisterEffect(e3)
end
-- 定义检索过滤函数thfilter，筛选可加入手卡且卡面记述「栗子球」卡名的魔法·陷阱卡
function c71036835.thfilter(c)
	-- 判定卡片c是否记述「栗子球」（40640057）、可以加入手卡，且为魔法或陷阱卡
	return aux.IsCodeListed(c,40640057) and c:IsAbleToHand() and c:IsType(TYPE_SPELL+TYPE_TRAP)
end
-- 定义①效果的target函数，检查卡组是否存在可检索目标并登记加入手卡的操作信息
function c71036835.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动条件检查（chk==0）：确认自己卡组存在至少1张符合thfilter条件的卡片
	if chk==0 then return Duel.IsExistingMatchingCard(c71036835.thfilter,tp,LOCATION_DECK,0,1,nil) end
	-- 登记连锁操作信息：预计从自己卡组将1张卡加入手卡
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
-- 定义①效果的operation函数，让玩家从卡组选择1张符合条件的魔法·陷阱卡加入手卡并向对方展示确认
function c71036835.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 向自己发送选择提示：请选择要加入手牌的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 让玩家从自己卡组中选择1张满足thfilter条件的卡
	local g=Duel.SelectMatchingCard(tp,c71036835.thfilter,tp,LOCATION_DECK,0,1,1,nil)
	if g:GetCount()>0 then
		-- 以效果原因将选中的卡加入其持有者的手卡
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		-- 向对方玩家展示确认刚刚加入手卡的卡
		Duel.ConfirmCards(1-tp,g)
	end
end
-- 定义字段诱发条件过滤函数cfilter：检查被战斗破坏的卡当前与破坏前控制者均为自己，且破坏前属于「栗子球」（0xa4）字段
function c71036835.cfilter(c,tp)
	return c:IsControler(tp) and c:IsPreviousControler(tp) and c:IsPreviousSetCard(0xa4)
end
-- 定义e2（其他己方「栗子球」怪兽被战斗破坏时）的condition函数，检查事件组eg中是否存在满足cfilter条件的卡
function c71036835.thcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(c71036835.cfilter,1,nil,tp)
end
-- 定义atfilter过滤函数：检查表侧表示、属于「栗子球」（0xa4）字段且攻击力在1以上的怪兽（注：脚本缺陷——此过滤器被negcon与negop共同复用，导致negcon在己方其他「栗子球」攻击力为0时误判不可发动，且negop漏掉己方场上非「栗子球」怪兽，不符合卡文及官方FAQ的「这张卡以外的自己场上的全部怪兽」）
function c71036835.atfilter(c)
	return c:IsSetCard(0xa4) and c:IsFaceup() and c:IsAttackAbove(1)
end
-- 定义②效果的condition函数，检查是否为对方回合且自己场上存在其他满足atfilter条件的怪兽
function c71036835.negcon(e,tp,eg,ep,ev,re,r,rp)
	-- 判定当前回合玩家不是自己且己方怪兽区存在除自身外满足atfilter的怪兽（缺陷：因复用atfilter要求IsAttackAbove(1)，若其他「栗子球」怪兽攻击力为0将导致无法发动）
	return Duel.GetTurnPlayer()~=tp and Duel.IsExistingMatchingCard(c71036835.atfilter,tp,LOCATION_MZONE,0,1,e:GetHandler())
end
-- 定义②效果的operation函数，获取己方怪兽区符合条件的其他怪兽，将它们攻击力直到回合结束时变为0并无效该次攻击（缺陷：排除自身未用aux.ExceptThisCard(e)，且错误使用atfilter导致仅处理「栗子球」怪兽并漏掉攻击力为0以外的非「栗子球」怪兽）
function c71036835.negop(e,tp,eg,ep,ev,re,r,rp)
	-- 【缺陷/YGO345】获取己方场上待归零攻击力的怪兽组：1)直接传入e:GetHandler()排除自身而未用aux.ExceptThisCard(e)，若连锁中自身离场再回场（规则上视为别卡）会被错误排除，正确写法应传入aux.ExceptThisCard(e)；2)同时误用atfilter(含IsSetCard(0xa4))，漏掉了卡文与官方FAQ要求的己方其他全部非「栗子球」怪兽，应改用Card.IsFaceup等全部怪兽过滤器
	local g=Duel.GetMatchingGroup(c71036835.atfilter,tp,LOCATION_MZONE,0,e:GetHandler())
	if #g==0 then return end
	-- 遍历待降低攻击力的怪兽组g中的每一只怪兽tc
	for tc in aux.Next(g) do
		-- 这张卡以外的自己场上的全部怪兽的攻击力直到回合结束时变成0
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_SET_ATTACK_FINAL)
		e1:SetValue(0)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e1)
	end
	-- 无效对方怪兽的那次攻击
	Duel.NegateAttack()
end
