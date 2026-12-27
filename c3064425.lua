--超重武者装留ビッグバン
-- 效果：
-- ①：自己主要阶段以自己场上1只「超重武者」怪兽为对象才能发动。自己的手卡·场上的这只怪兽当作守备力上升1000的装备卡使用给那只怪兽装备。
-- ②：自己场上有守备表示的「超重武者」怪兽存在，对方在战斗阶段把魔法·陷阱·怪兽的效果发动时，把墓地的这张卡除外才能发动。那个发动无效并破坏。那之后，场上的怪兽全部破坏，双方玩家受到1000伤害。
function c3064425.initial_effect(c)
	-- ①：自己主要阶段以自己场上1只「超重武者」怪兽为对象才能发动。自己的手卡·场上的这只怪兽当作装备卡使用给那只怪兽装备。（【脚本缺陷/YGO304】eqtg 的 if chkc then 分支缺少自身排除 chkc~=e:GetHandler()，与同函数 IsExistingTarget/SelectTarget 排除自身不一致；当从怪兽区发动时，暗迁士等转对象效果可能将对象转移到本卡自身）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(3064425,0))  --"给「超重武者」怪兽装备"
	e1:SetCategory(CATEGORY_EQUIP)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetRange(LOCATION_HAND+LOCATION_MZONE)
	e1:SetTarget(c3064425.eqtg)
	e1:SetOperation(c3064425.eqop)
	c:RegisterEffect(e1)
	-- ②：自己场上有守备表示的「超重武者」怪兽存在，对方在战斗阶段把魔法·陷阱·怪兽的效果发动时，把墓地的这张卡除外才能发动。那个发动无效并破坏。那之后，场上的怪兽全部破坏，双方玩家受到1000伤害。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(3064425,1))  --"无效并破坏"
	e2:SetCategory(CATEGORY_NEGATE+CATEGORY_DESTROY+CATEGORY_DAMAGE)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_CHAINING)
	e2:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DAMAGE_CAL)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCondition(c3064425.negcon)
	-- 设置②效果的发动代价为将墓地的这张卡自身作为代价表侧除外
	e2:SetCost(aux.bfgcost)
	e2:SetTarget(c3064425.negtg)
	e2:SetOperation(c3064425.negop)
	c:RegisterEffect(e2)
end
-- 筛选自己场上表侧表示的「超重武者」怪兽
function c3064425.filter(c)
	return c:IsFaceup() and c:IsSetCard(0x9a)
end
-- ①效果取对象检查：若校验转移对象(chkc)，确认其为自己场上表侧「超重武者」；若正常发动则确认魔陷区有空位且存在除自身外的可选对象
function c3064425.eqtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 对象转移校验分支：检查 chkc 是否为自己场上表侧「超重武者」（【脚本缺陷/YGO304】确认属真缺陷：缺少自身排除条件 and chkc~=e:GetHandler()，与第34、36行的 IsExistingTarget/SelectTarget 排除自身不一致。由于本卡可从怪兽区发动，若遭遇暗迁士等转移对象效果，将可能把本卡自身选为装备对象，导致非法自装备。应在返回条件中补充 and chkc~=e:GetHandler()）
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and c3064425.filter(chkc) end
	-- 检查自己魔法与陷阱区域是否有可用空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		-- 检查自己怪兽区是否存在除这张卡自身外的至少1只可成为对象的表侧「超重武者」怪兽
		and Duel.IsExistingTarget(c3064425.filter,tp,LOCATION_MZONE,0,1,e:GetHandler()) end
	-- 提示自己选择要装备对象的「超重武者」怪兽
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
	-- 以自己场上除自身外的1只表侧表示「超重武者」怪兽作为发动对象
	Duel.SelectTarget(tp,c3064425.filter,tp,LOCATION_MZONE,0,1,1,e:GetHandler())
end
-- ①效果处理：若自身仍关联且未在场上变为里侧，检查魔陷区空位及对象有效性；有效则将自身装备给目标怪兽并赋予装备限制与守备力上升1000效果，否则送墓
function c3064425.eqop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	if c:IsLocation(LOCATION_MZONE) and c:IsFacedown() then return end
	-- 获取发动时指定的对象怪兽
	local tc=Duel.GetFirstTarget()
	-- 检查魔陷区是否已满、对象是否控制权转移、变为里侧或失去联系
	if Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 or tc:IsControler(1-tp) or tc:IsFacedown() or not tc:IsRelateToEffect(e) then
		-- 若无法合法装备，则将这张卡自身以效果送去墓地
		Duel.SendtoGrave(c,REASON_EFFECT)
		return
	end
	-- 将这张卡自身作为装备卡装备给目标「超重武者」怪兽
	Duel.Equip(tp,c,tc)
	-- 设置装备对象限制效果：仅能装备给卡名含有「超重武者」的怪兽
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_EQUIP_LIMIT)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e1:SetReset(RESET_EVENT+RESETS_STANDARD)
	e1:SetValue(c3064425.eqlimit)
	c:RegisterEffect(e1)
	-- 当作守备力上升1000的装备卡使用
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_EQUIP)
	e2:SetCode(EFFECT_UPDATE_DEFENSE)
	e2:SetValue(1000)
	e2:SetReset(RESET_EVENT+RESETS_STANDARD)
	c:RegisterEffect(e2)
end
-- 定义装备对象限制函数：目标怪兽卡名必须含有「超重武者」
function c3064425.eqlimit(e,c)
	return c:IsSetCard(0x9a)
end
-- 筛选自己场上表侧守备表示的「超重武者」怪兽
function c3064425.cfilter(c)
	return c:IsPosition(POS_FACEUP_DEFENSE) and c:IsSetCard(0x9a)
end
-- ②效果发动条件：对方在战斗阶段发动可被无效的效果，且自己场上有表侧守备表示的「超重武者」怪兽
function c3064425.negcon(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前决斗阶段
	local ph=Duel.GetCurrentPhase()
	-- 检查发动者是否为对方、该连锁能否被无效，且当前处于战斗阶段（主1之后、主2之前）
	return ep~=tp and Duel.IsChainNegatable(ev) and ph>PHASE_MAIN1 and ph<PHASE_MAIN2
		-- 检查自己怪兽区是否存在至少1只表侧守备表示的「超重武者」怪兽
		and Duel.IsExistingMatchingCard(c3064425.cfilter,tp,LOCATION_MZONE,0,1,nil)
end
-- ②效果发动检查与信息登记：登记无效发动、破坏场上全部怪兽以及双方各受1000伤害的操作信息
function c3064425.negtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 设置无效发动操作信息：目标为正在发动的连锁卡 eg
	Duel.SetOperationInfo(0,CATEGORY_NEGATE,eg,1,0,0)
	-- 获取双方怪兽区域全部怪兽卡片组
	local g=Duel.GetMatchingGroup(aux.TRUE,tp,LOCATION_MZONE,LOCATION_MZONE,nil)
	-- 设置破坏操作信息：预计破坏双方场上的全部怪兽
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,g:GetCount(),0,0)
	-- 设置伤害操作信息：预计给与双方玩家各1000效果伤害
	Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,PLAYER_ALL,1000)
end
-- ②效果处理：无效对方效果发动并破坏该卡；若成功破坏则在中断处理后破坏场上全部怪兽，并同时给与双方玩家各1000效果伤害
function c3064425.negop(e,tp,eg,ep,ev,re,r,rp)
	-- 无效对方该连锁的效果发动，若原因卡仍与该效果相关联则尝试将其破坏
	if Duel.NegateActivation(ev) and re:GetHandler():IsRelateToEffect(re) and Duel.Destroy(eg,REASON_EFFECT)~=0 then
		-- 中断当前效果，使后续全破坏与伤害视为与前者不同时处理（会造成错时点）
		Duel.BreakEffect()
		-- 获取双方怪兽区域当前存在的全部怪兽卡片组
		local g=Duel.GetMatchingGroup(aux.TRUE,tp,LOCATION_MZONE,LOCATION_MZONE,nil)
		-- 将双方场上的全部怪兽以效果破坏，若未成功破坏任何怪兽则终止后续伤害
		if Duel.Destroy(g,REASON_EFFECT)==0 then return end
		-- 以分解步骤形式给与自己玩家 1000 效果伤害
		Duel.Damage(tp,1000,REASON_EFFECT,true)
		-- 以分解步骤形式给与对方玩家 1000 效果伤害
		Duel.Damage(1-tp,1000,REASON_EFFECT,true)
		-- 完成分解步骤伤害结算，统一触发伤害相关时点
		Duel.RDComplete()
	end
end
