--星遺物の加護
-- 效果：
-- 这个卡名的卡在1回合只能发动1张。
-- ①：以自己墓地2只卡名不同的「星杯」怪兽为对象才能发动。那些怪兽加入手卡。
-- ②：自己场上的连接状态的连接怪兽被战斗破坏的场合，可以作为代替把墓地的这张卡除外。
function c97648103.initial_effect(c)
	-- 这个卡名的卡在1回合只能发动1张。①：以自己墓地2只卡名不同的「星杯」怪兽为对象才能发动。那些怪兽加入手卡。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_TOHAND)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	-- 【真实缺陷/YGO263】卡文明文「这个卡名的卡在1回合只能发动1张」（卡片发动次数限制），但此处写作 e1:SetCountLimit(1,97648103)，缺少 +EFFECT_COUNT_CODE_OATH。实际影响：按普通效果使用次数计次，当这张卡的发动被「神之宣告」等无效时仍会错误计入次数，导致本回合无法发动第2张「星遗物的加护」。正确做法应改为 e1:SetCountLimit(1,97648103+EFFECT_COUNT_CODE_OATH)。
	e1:SetCountLimit(1,97648103)
	e1:SetTarget(c97648103.target)
	e1:SetOperation(c97648103.activate)
	c:RegisterEffect(e1)
	-- ②：自己场上的连接状态的连接怪兽被战斗破坏的场合，可以作为代替把墓地的这张卡除外。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e2:SetCode(EFFECT_DESTROY_REPLACE)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetTarget(c97648103.reptg)
	e2:SetValue(c97648103.repval)
	e2:SetOperation(c97648103.repop)
	c:RegisterEffect(e2)
end
-- ①效果取对象过滤函数：筛选可加入手卡且可成为本效果对象的「星杯」怪兽。
function c97648103.thfilter(c,e)
	return c:IsType(TYPE_MONSTER) and c:IsSetCard(0xfd) and c:IsAbleToHand() and c:IsCanBeEffectTarget(e)
end
-- ①效果的目标选择函数：检查自己墓地是否存在至少2只卡名不同的符合条件的「星杯」怪兽，让玩家选2只作为对象并声明回收操作信息。
function c97648103.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_GRAVE) and c97648103.thfilter(chkc,e) end
	-- 获取自己墓地中所有满足回收和取对象条件的「星杯」怪兽组。
	local g=Duel.GetMatchingGroup(c97648103.thfilter,tp,LOCATION_GRAVE,0,nil,e)
	if chk==0 then return g:GetClassCount(Card.GetCode)>=2 end
	-- 向自己玩家显示“请选择要加入手牌的卡”的选择提示。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 让玩家从候选组中选择2只卡名互不相同的「星杯」怪兽（使用 aux.dncheck 校验卡名不同）。
	local g1=g:SelectSubGroup(tp,aux.dncheck,false,2,2)
	-- 将选中的2只怪兽设为本次连锁的对象卡片。
	Duel.SetTargetCard(g1)
	-- 设置加入手卡的操作信息，目标为选中的2只对象怪兽，数量为2。
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,g1,2,0,0)
end
-- ①效果处理函数：获取连锁对象中仍与本效果有联系的怪兽，将它们加入手卡。
function c97648103.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 从当前连锁信息中获取发动时指定的对象卡片组。
	local g=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS)
	local sg=g:Filter(Card.IsRelateToEffect,nil,e)
	if sg:GetCount()>0 then
		-- 以效果原因将仍与本效果有联系的对象怪兽加入各自持有者的手卡。
		Duel.SendtoHand(sg,nil,REASON_EFFECT)
	end
end
-- ②效果代替破坏的过滤函数：判定卡片是否为自己场上表侧表示、因战斗被破坏且处于连接状态的连接怪兽。
function c97648103.repfilter(c,tp)
	return c:IsFaceup() and c:IsControler(tp) and c:IsReason(REASON_BATTLE)
		and c:IsType(TYPE_LINK) and c:IsLinkState()
end
-- ②效果的代替破坏目标函数：检查墓地的这张卡是否可被除外且事件组中存在符合条件的连接怪兽，若是则询问玩家是否适用代替破坏。
function c97648103.reptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsAbleToRemove() and eg:IsExists(c97648103.repfilter,1,nil,tp) end
	-- 弹出是否适用此卡代替破坏效果的确认对话框（提示文本编号96）。
	return Duel.SelectEffectYesNo(tp,e:GetHandler(),96)
end
-- ②效果的代替破坏范围回调：对即将被破坏的每张卡判定是否适用 repfilter 代替破坏条件。
function c97648103.repval(e,c)
	return c97648103.repfilter(c,e:GetHandlerPlayer())
end
-- ②效果的代替破坏执行函数：将墓地的这张卡作为代替表侧表示除外。
function c97648103.repop(e,tp,eg,ep,ev,re,r,rp)
	-- 以效果原因将墓地的这张卡表侧表示除外，代替原本的战斗破坏。
	Duel.Remove(e:GetHandler(),POS_FACEUP,REASON_EFFECT)
end
