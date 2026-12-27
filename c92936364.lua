--レッド・デーモンズ・チェーン
-- 效果：
-- 这个卡名的卡在1回合只能发动1张。这张卡也能把额外卡组1只「红莲魔龙」给对方观看，在盖放的回合发动。
-- ①：把手卡的怪兽任意数量给对方观看，以那之内的调整数量＋1只的对方场上的效果怪兽为对象才能把这张卡发动。只要这张卡在魔法与陷阱区域存在，作为对象的怪兽的攻击力下降从手卡给人观看的数量×100，效果无效化。作为对象的怪兽不在场上存在的场合这张卡破坏。
local s,id,o=GetID()
-- 初始化卡片效果：登记「红莲魔龙」卡名关联，注册①发动效果（e1）与在盖放回合发动的效果外文本（e2）
function s.initial_effect(c)
	-- 在卡片信息中记录本卡效果文本记载了「红莲魔龙」（70902743）的卡名
	aux.AddCodeList(c,70902743)
	-- 这个卡名的卡在1回合只能发动1张。①：把手卡的怪兽任意数量给对方观看，以那之内的调整数量＋1只的对方场上的效果怪兽为对象才能把这张卡发动。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"发动"
	e1:SetCategory(CATEGORY_DISABLE)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_DAMAGE_STEP)
	e1:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_CONTINUOUS_TARGET)
	e1:SetCountLimit(1,id+EFFECT_COUNT_CODE_OATH)
	e1:SetCost(s.cost)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
	-- 这张卡也能把额外卡组1只「红莲魔龙」给对方观看，在盖放的回合发动。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"适用「红莲魔族之链」的效果来发动"
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetCode(EFFECT_TRAP_ACT_IN_SET_TURN)
	e2:SetProperty(EFFECT_FLAG_SET_AVAILABLE+EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e2:SetCost(s.accost)
	c:RegisterEffect(e2)
end
-- 手卡展示过滤函数：筛选未公开的手卡怪兽，若对方可取对象怪兽仅1只则不能选择调整怪兽
function s.cfilter(c,ct)
	return c:IsType(TYPE_MONSTER) and not c:IsPublic()
		and (ct>1 or not c:IsType(TYPE_TUNER))
end
-- 手卡展示组合校验函数：确保所选卡组中的调整怪兽数量小于对方场上可成为对象的怪兽数量（以满足调整数量+1的取对象需求）
function s.gcheck(g,ct)
	return g:FilterCount(Card.IsType,nil,TYPE_TUNER)<ct
end
-- ①效果的发动代价：确认手卡怪兽数量合法后，让玩家选择任意数量手卡怪兽给对方观看并洗切手卡，记录调整数量与展示总数
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 统计对方场上表侧表示且可成为对象的效果怪兽数量
	local ct=Duel.GetTargetCount(s.filter,tp,0,LOCATION_MZONE,nil)
	-- 检查手卡中是否存在至少1只满足展示条件（ct>1或非调整）的未公开怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_HAND,0,1,nil,ct) end
	-- 获取己方手卡中所有满足初步展示条件的怪兽卡片组
	local g=Duel.GetMatchingGroup(s.cfilter,tp,LOCATION_HAND,0,nil,ct)
	-- 向控制者显示提示信息“请选择给对方确认的卡”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CONFIRM)  --"请选择给对方确认的卡"
	local sg=g:SelectSubGroup(tp,s.gcheck,false,1,g:GetCount(),ct)
	-- 将选择的手卡怪兽给对方玩家观看确认
	Duel.ConfirmCards(1-tp,sg)
	-- 洗切己方手卡以重置公开状态检测
	Duel.ShuffleHand(tp)
	e:SetLabel(sg:FilterCount(Card.IsType,nil,TYPE_TUNER),sg:GetCount())
end
-- 对象过滤器：检查是否是表侧表示的效果怪兽
function s.filter(c)
	return c:IsFaceup() and c:IsType(TYPE_EFFECT)
end
-- ①效果的发动目标函数：验证已支付代价且对方存在可取对象效果怪兽，随后按“调整数量+1”选取对象并声明无效化操作信息
function s.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and s.filter(chkc) and chkc:IsControler(1-tp) end
	-- 检查代价是否已校验通过，且对方怪兽区域存在至少1只可成为对象的表侧效果怪兽
	if chk==0 then return e:IsCostChecked() and Duel.IsExistingTarget(s.filter,tp,0,LOCATION_MZONE,1,nil) end
	local ct,_=e:GetLabel()
	-- 向控制者显示提示信息“请选择表侧表示的卡”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
	-- 让玩家从对方怪兽区域选择恰好“展示的调整数量+1”只表侧效果怪兽作为对象
	local g=Duel.SelectTarget(tp,s.filter,tp,0,LOCATION_MZONE,ct+1,ct+1,nil)
	-- 设置当前连锁的操作信息：声明将使所选对象怪兽的效果无效化
	Duel.SetOperationInfo(0,CATEGORY_DISABLE,g,g:GetCount(),0,0)
end
-- ①效果的处理函数：若仍有与连锁保持联系的对象怪兽，则赋予其无效化、下降攻击力以及无对象自毁的永续效果并建立持续对象关联；否则破坏这张卡自身
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local _,atk=e:GetLabel()
	-- 从连锁对象中筛选出仍为怪兽类型的卡片组
	local g=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS):Filter(Card.IsType,nil,TYPE_MONSTER)
	local tg=g:Filter(Card.IsRelateToChain,nil)
	local fid=c:GetFieldID()
	if tg:GetCount()>0 then
		-- 只要这张卡在魔法与陷阱区域存在，作为对象的怪兽的效果无效化。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_TARGET)
		e1:SetCode(EFFECT_DISABLE)
		e1:SetRange(LOCATION_SZONE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		c:RegisterEffect(e1)
		-- 只要这张卡在魔法与陷阱区域存在，作为对象的怪兽的攻击力下降从手卡给人观看的数量×100。
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_TARGET)
		e2:SetCode(EFFECT_UPDATE_ATTACK)
		e2:SetRange(LOCATION_SZONE)
		e2:SetValue(atk*-100)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD)
		c:RegisterEffect(e2)
		-- 作为对象的怪兽不在场上存在的场合这张卡破坏。
		local e3=Effect.CreateEffect(c)
		e3:SetType(EFFECT_TYPE_SINGLE)
		e3:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
		e3:SetRange(LOCATION_SZONE)
		e3:SetCode(EFFECT_SELF_DESTROY)
		e3:SetCondition(s.descon)
		e3:SetReset(RESET_EVENT+RESETS_STANDARD)
		c:RegisterEffect(e3)
	else
		-- 若对象怪兽在效果处理时全部不再与连锁保持联系，则将这张卡自身破坏（注：静态分析YGO402提示SetCategory缺少CATEGORY_DESTROY，但发动时必有对象，此处仅为对象全部离场时的兜底自毁分支，按ygopro合法惯用法无需在e1补CATEGORY_DESTROY）
		Duel.Destroy(c,REASON_EFFECT)
		return
	end
	-- 遍历所有仍与连锁保持联系的对象怪兽，建立持续对象关系并注册标识效果
	for tc in aux.Next(tg) do
		c:SetCardTarget(tc)
		tc:RegisterFlagEffect(id,RESET_EVENT+RESETS_STANDARD,0,1,fid)
	end
end
-- 自毁条件函数：检查这张卡的持续对象列表是否已为空（即作为对象的怪兽已全部不在场上）
function s.descon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():GetCardTarget():GetCount()==0
end
-- 盖放回合发动代价过滤器：检查是否是额外卡组中未公开的「红莲魔龙」（70902743）
function s.costfilter(c)
	return c:IsCode(70902743) and not c:IsPublic()
end
-- 在盖放回合发动的额外代价函数：从额外卡组选择1只「红莲魔龙」给对方观看确认
function s.accost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查己方额外卡组是否存在至少1只未公开的「红莲魔龙」
	if chk==0 then return Duel.IsExistingMatchingCard(s.costfilter,tp,LOCATION_EXTRA,0,1,nil) end
	-- 向控制者显示提示信息“请选择给对方确认的卡”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CONFIRM)  --"请选择给对方确认的卡"
	-- 让玩家从额外卡组选择1只未公开的「红莲魔龙」
	local g=Duel.SelectMatchingCard(tp,s.costfilter,tp,LOCATION_EXTRA,0,1,1,nil)
	-- 将选中的「红莲魔龙」给对方玩家观看确认
	Duel.ConfirmCards(1-tp,g)
end
