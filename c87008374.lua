--ZW－不死鳥弩弓
-- 效果：
-- 这张卡可以从手卡当作装备卡使用给自己场上的「混沌No.39 希望皇 霍普雷」装备。用这个效果把这张卡装备的怪兽的攻击力上升1100。此外，装备怪兽战斗破坏对方怪兽时，给与对方基本分1000分伤害。「异热同心武器-不死鸟弩弓」在自己场上只能有1张表侧表示存在。
function c87008374.initial_effect(c)
	c:SetUniqueOnField(1,0,87008374)
	-- 这张卡可以从手卡当作装备卡使用给自己场上的「混沌No.39 希望皇 霍普雷」装备。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(87008374,0))  --"装备"
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCategory(CATEGORY_EQUIP)
	e1:SetRange(LOCATION_HAND)
	e1:SetCondition(c87008374.eqcon)
	e1:SetTarget(c87008374.eqtg)
	e1:SetOperation(c87008374.eqop)
	c:RegisterEffect(e1)
	-- 此外，装备怪兽战斗破坏对方怪兽时，给与对方基本分1000分伤害。[脚本缺陷 YGO402/YGO398] e3 注册时漏写了 e3:SetCategory(CATEGORY_DAMAGE)；且触发条件 damcon 未校验被破坏怪兽是否为对方怪兽。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(87008374,1))  --"伤害"
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e3:SetCode(EVENT_BATTLE_DESTROYING)
	e3:SetRange(LOCATION_SZONE)
	e3:SetCondition(c87008374.damcon)
	e3:SetTarget(c87008374.damtg)
	e3:SetOperation(c87008374.damop)
	c:RegisterEffect(e3)
end
-- 定义①效果的发动条件 eqcon：检查这张卡在自己场上的唯一性（“异热同心武器-不死鸟弩弓”在自己场上只能有1张表侧表示存在）
function c87008374.eqcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():CheckUniqueOnField(tp)
end
-- 定义装备对象筛选函数 filter：检查怪兽是否表侧表示且卡名为「混沌No.39 希望皇 霍普雷」（56840427）
function c87008374.filter(c)
	return c:IsFaceup() and c:IsCode(56840427)
end
-- 定义①效果的发动检测与取对象函数 eqtg：确认自己魔法与陷阱区有空位且存在可装备的对象怪兽
function c87008374.eqtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and c87008374.filter(chkc) end
	-- 发动可行性检查：确认自己魔法与陷阱区至少有1个可用空格
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		-- 并且确认自己怪兽区至少存在1只满足 filter 且可作为效果对象的「混沌No.39 希望皇 霍普雷」
		and Duel.IsExistingTarget(c87008374.filter,tp,LOCATION_MZONE,0,1,nil) end
	-- 向操作玩家提示“请选择要装备的卡”的选择消息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
	-- 让操作玩家从自己怪兽区选择1只满足条件的「混沌No.39 希望皇 霍普雷」设为对象
	Duel.SelectTarget(tp,c87008374.filter,tp,LOCATION_MZONE,0,1,1,nil)
end
-- 定义①效果的处理函数 eqop：若自身仍与当前效果保持联系，检查装备条件是否仍成立；不成立则送去墓地，成立则调用 zw_equip_monster 执行装备
function c87008374.eqop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	-- 获取当前连锁指定的对象怪兽 tc
	local tc=Duel.GetFirstTarget()
	-- 检查自己魔陷区是否已满、对象是否移至对方场上/变成里侧/失去联系，或自身已违反唯一性限制
	if Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 or tc:IsControler(1-tp) or tc:IsFacedown() or not tc:IsRelateToEffect(e) or not c:CheckUniqueOnField(tp) then
		-- 若上述任一装备条件不再满足，则将这张卡以效果原因（REASON_EFFECT）送去墓地
		Duel.SendtoGrave(c,REASON_EFFECT)
		return
	end
	c87008374.zw_equip_monster(c,tp,tc)
end
-- 定义装备辅助函数 zw_equip_monster：将这张卡装备给目标怪兽 tc，并注册装备对象限制（EFFECT_EQUIP_LIMIT）与攻击力上升1100的装备效果
function c87008374.zw_equip_monster(c,tp,tc)
	-- 执行 Duel.Equip 将这张卡作为装备魔法卡装备给目标怪兽 tc；若装备失败则直接返回
	if not Duel.Equip(tp,c,tc) then return end
	-- 限制此装备卡只能装备给被选中的那只「混沌No.39 希望皇 霍普雷」（注：eqlimit 未额外限定控制者为 tp）
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_EQUIP_LIMIT)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e1:SetReset(RESET_EVENT+RESETS_STANDARD)
	e1:SetValue(c87008374.eqlimit)
	e1:SetLabelObject(tc)
	c:RegisterEffect(e1)
	-- 用这个效果把这张卡装备的怪兽的攻击力上升1100。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_EQUIP)
	e2:SetCode(EFFECT_UPDATE_ATTACK)
	e2:SetValue(1100)
	e2:SetReset(RESET_EVENT+RESETS_STANDARD)
	c:RegisterEffect(e2)
end
-- 定义伤害效果的触发条件 damcon：检查当前装备怪兽是否在本次战斗破坏怪兽的卡片组 eg 中（存在漏校验被破坏怪兽控制者的缺陷，详见第68行）
function c87008374.damcon(e,tp,eg,ep,ev,re,r,rp)
	local ec=e:GetHandler():GetEquipTarget()
	-- [脚本缺陷 YGO398] 卡文写明“装备怪兽战斗破坏对方怪兽时”，但 eqlimit 未限定装备怪兽必须在自己场上，且此处仅校验 `ec and eg:IsContains(ec)`，未校验被破坏怪兽 `ec:GetBattleTarget()` 的控制者是否为对方（1-tp）。若装备怪兽控制权被夺取后战斗破坏了己方（tp）怪兽，仍会误触发给对方造成1000伤害；应同时校验被破坏怪兽控制者（如 `ec:GetBattleTarget():IsPreviousControler(1-tp)` 或 `ec:IsControler(tp)`）。
	return ec and eg:IsContains(ec)
end
-- 定义伤害效果的目标函数 damtg：设置对象玩家为对方、参数为 1000，并声明伤害操作信息
function c87008374.damtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 将当前连锁的对象玩家设置为对方（1-tp）
	Duel.SetTargetPlayer(1-tp)
	-- 将当前连锁的对象参数（伤害数值）设置为 1000
	Duel.SetTargetParam(1000)
	-- 声明本次连锁的操作信息为给与对方 1000 点效果伤害（CATEGORY_DAMAGE）
	Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,1000)
end
-- 定义伤害效果的处理函数 damop：取出连锁信息中的对象玩家与伤害值并造成效果伤害
function c87008374.damop(e,tp,eg,ep,ev,re,r,rp)
	-- 从当前连锁信息中取出预先设定的对象玩家 p 和伤害数值 d
	local p,d=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER,CHAININFO_TARGET_PARAM)
	-- [脚本缺陷 YGO402] 以效果原因（REASON_EFFECT）给与玩家 p（对方）d（1000）点伤害。但效果 e3 注册时完全漏写了 SetCategory（缺少 `e3:SetCategory(CATEGORY_DAMAGE)`），虽然 damtg 中有 SetOperationInfo，仍会导致依赖 Effect.GetCategory / IsHasCategory 的判定或 AI 逻辑无法识别 e3 为伤害效果；应在 initial_effect 注册 e3 时补充 `e3:SetCategory(CATEGORY_DAMAGE)`。
	Duel.Damage(p,d,REASON_EFFECT)
end
-- 定义装备对象限制函数 eqlimit：仅允许装备在通过 SetLabelObject 记录的最初那只怪兽身上
function c87008374.eqlimit(e,c)
	return c==e:GetLabelObject()
end
